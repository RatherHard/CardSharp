import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../application/decks_controller.dart';
import '../application/deck_list_state.dart';
import '../domain/deck.dart';
import '../domain/deck_import.dart';
import '../domain/deck_repository.dart';
import '../domain/sample_deck.dart';
import 'deck_failure_message.dart';
import '../../folders/application/folders_controller.dart';
import '../../folders/domain/folder_repository.dart';
import '../../folders/presentation/widgets/folder_tile.dart';
import '../../search/application/search_controller.dart';
import '../../search/application/search_query.dart';
import '../../search/domain/search_results.dart';
import '../../search/presentation/search_results_view.dart';
import 'widgets/deck_cover.dart';
import 'widgets/deck_drag.dart';
import 'widgets/shelf_grid.dart';
import '../../../core/di/service_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/route_observer.dart';
import '../../../shared/widgets/list_state_views.dart';
import '../../../shared/widgets/name_input_dialog.dart';

/// 书架首页：文件夹与卡片集同层混排 + 搜索 + 新建入口。
///
/// 交互约定（人类已确认）：
/// - 每行固定 3 个，先文件夹、后未分类卡片集；
/// - 点卡片集进入详情页，点文件夹进入文件夹页；
/// - 长按任意一格进入编辑态：可拖动换位、拖进文件夹、拖到垃圾桶删除；
///   编辑态里点格子是多选，选中后可「移动到文件夹」。
class ShelfPage extends ConsumerStatefulWidget {
  const ShelfPage({this.onOpenDrawer, super.key});

  /// 打开侧栏的回调。外部注入时优先使用；为 null 时退回 `Scaffold.of`，
  /// 这样在 shell 路由里由路由直接构建（拿不到外层回调）时也能打开侧栏。
  final VoidCallback? onOpenDrawer;

  @override
  ConsumerState<ShelfPage> createState() => _ShelfPageState();
}

class _ShelfPageState extends ConsumerState<ShelfPage> with RouteAware {
  final TextEditingController _searchController = TextEditingController();

  /// 搜索框的焦点节点。
  ///
  /// 必须自己持有：不主动收起的话，从别的页面返回时 Flutter 会把焦点还给
  /// 「上次聚焦的输入框」，键盘自己弹出来、看起来像自动开始搜索。
  final FocusNode _searchFocus = FocusNode();

  /// 编辑态：长按进入。进入后格子可拖动、底部出现垃圾桶（F8/F11）。
  bool _editing = false;

  /// 编辑态里被选中的卡片集（用于批量「移动到文件夹」，F9）。
  final Set<String> _selectedDeckIds = <String>{};

  /// 正在被拖走的格子（卡片集或文件夹）：拖动期间它们压黑，松手清空。
  final Set<String> _draggingIds = <String>{};

  /// 是否已经把这个页面挂到 `shelfRouteObserver` 上（避免重复订阅）。
  bool _routeSubscribed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    if (!_routeSubscribed && route is ModalRoute<void>) {
      shelfRouteObserver.subscribe(this, route);
      _routeSubscribed = true;
    }
  }

  /// 有别的页面压到书架上面（回收站、我的仓库、设置、详情页……）：
  /// 退出编辑态，并把搜索框的焦点收起来（否则返回时键盘会自己弹出来）。
  @override
  void didPushNext() {
    _exitEdit();
    _searchFocus.unfocus();
  }

  /// 从别的页面返回书架：再收一次焦点，防止 Flutter 把焦点还给搜索框。
  @override
  void didPopNext() {
    _searchFocus.unfocus();
  }

  @override
  void dispose() {
    if (_routeSubscribed) {
      shelfRouteObserver.unsubscribe(this);
    }
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog() async {
    final String? title = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => const NameInputDialog(
        title: AppStrings.shelfCreateTooltip,
        hint: AppStrings.createDeckFieldHint,
        fieldKey: 'create_deck_field',
        cancelKey: 'create_deck_cancel',
        confirmKey: 'create_deck_confirm',
      ),
    );
    if (title == null || !mounted) {
      return;
    }
    try {
      await ref.read(decksControllerProvider.notifier).create(title);
    } on DeckException catch (error) {
      // 数据层只给失败原因，文案由 `deckFailureMessage` 统一给出。
      _showError(deckFailureMessage(error.failure) ?? AppStrings.shelfCreateFailed);
    } on ApiError catch (error) {
      // 后端已给出可展示的说明，直接用，不再套「请重试」。
      _showError(error.message ?? AppStrings.unknownError);
    } on Object {
      _showError(AppStrings.shelfCreateFailed);
    }
  }

  /// 新建文件夹（`docs/02` FR-2.1）。输入形态与新建卡片集一致，
  /// 建完由 `FoldersController` 刷新文件夹列表，首页立刻出现这一格。
  Future<void> _openCreateFolderDialog() async {
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => const NameInputDialog(
        title: AppStrings.shelfAddMenuCreateFolder,
        hint: AppStrings.createFolderFieldHint,
        fieldKey: 'create_folder_field',
        cancelKey: 'create_folder_cancel',
        confirmKey: 'create_folder_confirm',
      ),
    );
    if (name == null || !mounted) {
      return;
    }
    try {
      await ref.read(foldersControllerProvider).create(name);
    } on Object {
      _showError(AppStrings.shelfCreateFolderFailed);
    }
  }

  /// 「+」先弹菜单：导入卡片集 / 导入示例 / 新建卡片集 / 新建文件夹。
  Future<void> _openAddMenu() async {
    final _AddAction? action = await showModalBottomSheet<_AddAction>(
      context: context,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              key: const ValueKey<String>('shelf_menu_import'),
              leading: const Icon(Icons.file_open_outlined),
              title: const Text(AppStrings.shelfAddMenuImport),
              onTap: () => Navigator.of(context).pop(_AddAction.importDeck),
            ),
            // 内置示例：没有后端、手机里也没有现成 json 时的演示入口。
            ListTile(
              key: const ValueKey<String>('shelf_menu_import_sample'),
              leading: const Icon(Icons.auto_awesome_outlined),
              title: const Text(AppStrings.shelfAddMenuImportSample),
              onTap: () => Navigator.of(context).pop(_AddAction.importSampleDeck),
            ),
            ListTile(
              key: const ValueKey<String>('shelf_menu_create'),
              leading: const Icon(Icons.create_new_folder_outlined),
              title: const Text(AppStrings.shelfAddMenuCreate),
              onTap: () => Navigator.of(context).pop(_AddAction.createDeck),
            ),
            ListTile(
              key: const ValueKey<String>('shelf_menu_create_folder'),
              leading: const Icon(Icons.folder_outlined),
              title: const Text(AppStrings.shelfAddMenuCreateFolder),
              onTap: () => Navigator.of(context).pop(_AddAction.createFolder),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case _AddAction.createDeck:
        await _openCreateDialog();
      case _AddAction.createFolder:
        await _openCreateFolderDialog();
      case _AddAction.importDeck:
        await _pickAndImportDeck();
      case _AddAction.importSampleDeck:
        await _importSampleDeck();
    }
  }

  /// 用户自选文件 → 解析 → 写入。取消选择时静默返回。
  Future<void> _pickAndImportDeck() async {
    final String? text = await ref.read(importFilePickerProvider).pickJsonText();
    if (text == null || !mounted) {
      return;
    }
    await _applyImport(text);
  }

  /// 应用内置示例 → 解析 → 写入。与自选文件共用 `_applyImport`。
  Future<void> _importSampleDeck() async {
    final SampleDeck? sample = await showModalBottomSheet<SampleDeck>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
              child: Text(
                AppStrings.shelfSamplePickerTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              key: const ValueKey<String>('shelf_sample_naiwa'),
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.sampleDeckTitle),
              subtitle: const Text(AppStrings.shelfSampleNaiwaHint),
              onTap: () => Navigator.of(context).pop(SampleDeck.naiwaFamily),
            ),
            ListTile(
              key: const ValueKey<String>('shelf_sample_mini_world'),
              leading: const Icon(Icons.extension_outlined),
              title: const Text(AppStrings.sampleDeckMiniWorldTitle),
              subtitle: const Text(AppStrings.shelfSampleMiniWorldHint),
              onTap: () => Navigator.of(context).pop(SampleDeck.miniWorld),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (sample == null || !mounted) {
      return;
    }
    try {
      final String text = await ref.read(bundledDeckLoaderProvider).loadSampleDeck(sample);
      if (!mounted) {
        return;
      }
      await _applyImport(text);
    } on Object {
      _showError(AppStrings.importFailed);
    }
  }

  /// 把一份卡片集 JSON 写入本地仓储，并给出反馈。
  Future<void> _applyImport(String text) async {
    try {
      final DeckImport data = parseDeckImport(text);
      final Deck deck = await ref.read(decksControllerProvider.notifier).importDeck(data);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppStrings.importSucceeded(deck.title))));
    } on DeckImportException catch (error) {
      _showError(_importErrorMessage(error.error));
    } on DeckException catch (error) {
      // 重名 / 权威编号在回收站：都发生在写库阶段，不是文件格式问题。
      _showError(
        deckFailureMessage(error.failure) ??
            (error.failure == DeckFailure.authorityInTrash
                ? AppStrings.importDeckInTrash
                : AppStrings.importFailed),
      );
    } on ApiError catch (error) {
      _showError(error.message ?? AppStrings.unknownError);
    } on Object {
      _showError(AppStrings.importFailed);
    }
  }

  String _importErrorMessage(DeckImportError error) => switch (error) {
    DeckImportError.invalidJson => AppStrings.importErrorInvalidJson,
    DeckImportError.notAnObject => AppStrings.importErrorNotAnObject,
    DeckImportError.missingTitle => AppStrings.importErrorMissingTitle,
    DeckImportError.missingCards => AppStrings.importErrorMissingCards,
    DeckImportError.invalidDeck => AppStrings.importErrorInvalidDeck,
    DeckImportError.invalidCard => AppStrings.importErrorInvalidCard,
    DeckImportError.unsupportedCardType => AppStrings.importErrorUnsupportedCardType,
  };

  // ------------------------------------------------------------ 编辑态与拖拽

  /// 长按任意一格进入编辑态（F11：删除不再是长按确认，而是拖到垃圾桶）。

  void _exitEdit() {
    if (_editing) {
      setState(() {
        _editing = false;
        _selectedDeckIds.clear();
        _draggingIds.clear();
      });
    }
  }

  /// 拖动开始：进编辑态，并记下「正在被搬走的是哪些格子」（用来压黑）。
  void _startDrag(List<String> ids) {
    setState(() {
      _draggingIds
        ..clear()
        ..addAll(ids);
    });
  }

  /// 拖动结束：清掉标记；如果是「长按拿起」那一次，顺便把编辑态打开
  /// （松手后停留在编辑态，符合「长按进入编辑态」的老习惯）。
  void _endDrag() {
    if (_draggingIds.isEmpty && _editing) {
      return;
    }
    setState(() {
      _draggingIds.clear();
      _editing = true;
    });
  }

  void _toggleDeckSelection(String deckId) {
    setState(() {
      if (!_selectedDeckIds.remove(deckId)) {
        _selectedDeckIds.add(deckId);
      }
    });
  }

  /// 卡片集拖到另一格：整批（选中的那些）插到那一格的位置，然后存下新顺序。
  Future<void> _reorderTo(List<String> deckIds, int targetIndex, List<Deck> visible) async {
    final List<Deck> moving = <Deck>[
      for (final String id in deckIds)
        for (final Deck deck in visible)
          if (deck.id == id) deck,
    ];
    if (moving.isEmpty) {
      return;
    }
    final List<Deck> next = <Deck>[
      for (final Deck deck in visible)
        if (!deckIds.contains(deck.id)) deck,
    ];
    next.insertAll(targetIndex.clamp(0, next.length), moving);

    try {
      await ref.read(decksControllerProvider.notifier).reorder(<String>[
        for (final Deck deck in next) deck.id,
      ]);
    } on Object {
      _showError(AppStrings.shelfReorderFailed);
    }
  }

  /// 文件夹拖到另一格：只重排文件夹之间的先后（F8 的文件夹那一半）。
  Future<void> _reorderFolderTo(
    String folderId,
    int targetIndex,
    List<FolderSummary> folders,
  ) async {
    final int from = folders.indexWhere((FolderSummary folder) => folder.id == folderId);
    if (from < 0) {
      return;
    }
    final FolderSummary moved = folders[from];
    final List<FolderSummary> next = List<FolderSummary>.of(folders)..removeAt(from);
    next.insert(targetIndex.clamp(0, next.length), moved);

    try {
      await ref.read(foldersControllerProvider).reorder(<String>[
        for (final FolderSummary folder in next) folder.id,
      ]);
    } on Object {
      _showError(AppStrings.shelfReorderFailed);
    }
  }

  /// 卡片集拖到文件夹格子上：移进那个文件夹，它们会从首页消失（F7）。
  ///
  /// 一次可能是一批（多选后拖任意一个，拖的是整批）。
  Future<void> _moveIntoFolder(List<String> deckIds, String folderId) async {
    try {
      await ref.read(decksControllerProvider.notifier).moveManyToFolder(deckIds, folderId);
      if (!mounted) {
        return;
      }
      setState(() => _selectedDeckIds.clear());
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStrings.folderMoveDone)));
    } on Object {
      _showError(AppStrings.shelfMoveFailed);
    }
  }

  /// 拖到垃圾桶：整批进回收站（可恢复），编辑态保持，方便接着收拾别的。
  Future<void> _trashDecks(List<String> deckIds) async {
    try {
      for (final String id in deckIds) {
        await ref.read(decksControllerProvider.notifier).delete(id);
      }
      if (mounted) {
        setState(() => _selectedDeckIds.removeAll(deckIds));
      }
    } on DeckException catch (error) {
      _showError(deckFailureMessage(error.failure) ?? AppStrings.shelfDeleteFailed);
    } on Object {
      _showError(AppStrings.shelfDeleteFailed);
    }
  }

  /// 拖到垃圾桶的文件夹：文件夹进回收站，里面的卡片集移回首页（F12/F15）。
  ///
  /// 卡片集清单由仓储自己查（不受列表分页影响），页面不再凑名单。
  Future<void> _trashFolder(String folderId) async {
    try {
      await ref.read(foldersControllerProvider).trash(folderId);
      // 卡片集的归属变了（回到未分类），书架要重拉一次才对得上。
      ref.invalidate(decksControllerProvider);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStrings.folderTrashDone)));
    } on Object {
      _showError(AppStrings.shelfDeleteFailed);
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<DeckListState> decksAsync = ref.watch(decksControllerProvider);
    final AsyncValue<List<FolderSummary>> foldersAsync = ref.watch(folderListProvider);
    final SearchQuery query = ref.watch(searchQueryProvider);
    return Column(
      children: <Widget>[
        _ShelfTopBar(
          searchController: _searchController,
          searchFocus: _searchFocus,
          hasKeyword: query.isActive,
          onOpenDrawer: widget.onOpenDrawer ?? () => Scaffold.of(context).openDrawer(),
          onKeywordChanged: (String value) =>
              ref.read(searchQueryProvider.notifier).setKeyword(value),
          onClearKeyword: () {
            _searchController.clear();
            ref.read(searchQueryProvider.notifier).clear();
          },
          onCreate: _openAddMenu,
          editing: _editing,
          onDone: _exitEdit,
          selectedCount: _selectedDeckIds.length,
        ),
        // 文件夹读失败不该把整页卡片集也拖黑：卡片集照常显示，这里只给一条可重试的提示。
        if (foldersAsync.hasError && !query.isActive)
          InlineErrorBar(
            key: const ValueKey<String>('shelf_folder_error'),
            message: AppStrings.folderLoadErrorTitle,
            retryKey: 'shelf_folder_retry',
            onRetry: () => ref.invalidate(folderListProvider),
          ),
        Expanded(
          // 拖东西时整块书架轻轻缩一下并压暗，等松手再弹回去——
          // 这是「拿起来了」最直观的反馈。
          child: AnimatedScale(
            scale: _draggingIds.isEmpty ? 1 : 0.97,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: _draggingIds.isEmpty ? 1 : 0.9,
              duration: const Duration(milliseconds: 160),
              child: query.isActive
                  ? _buildSearchBody(context)
                  : NotificationListener<ScrollNotification>(
                      onNotification: (ScrollNotification notification) {
                        if (notification.metrics.pixels >=
                            notification.metrics.maxScrollExtent - 200) {
                          ref.read(decksControllerProvider.notifier).loadMore();
                        }
                        return false;
                      },
                      child: switch (decksAsync) {
                        AsyncData<DeckListState>(:final DeckListState value) => _buildGrid(
                          context,
                          value,
                          foldersAsync.value ?? const <FolderSummary>[],
                        ),
                        AsyncError<DeckListState>() => ErrorStateView(
                          key: const ValueKey<String>('shelf_error_state'),
                          title: AppStrings.shelfLoadErrorTitle,
                          retryKey: 'shelf_retry_button',
                          onRetry: () => ref.invalidate(decksControllerProvider),
                        ),
                        _ => const Center(child: CircularProgressIndicator()),
                      },
                    ),
            ),
          ),
        ),
        // 底部整条都是垃圾桶投放区（F11）：编辑态常驻；长按拿起那一刻也先露出来。
        if (_editing || _draggingIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: DragActionZone(
              key: const ValueKey<String>('shelf_edit_trash'),
              icon: Icons.delete_outline,
              label: AppStrings.shelfEditTrashHint,
              danger: true,
              onAccept: (ShelfDragItem item) {
                if (item.isFolder) {
                  _trashFolder(item.id);
                } else {
                  _trashDecks(item.ids);
                }
              },
            ),
          ),
      ],
    );
  }

  /// 搜索态：一次全量搜索，结果按层级分档（文件夹 → 卡片集 → 卡片）。
  Widget _buildSearchBody(BuildContext context) {
    return ref
        .watch(shelfSearchResultsProvider)
        .when(
          data: (ShelfSearchResults results) => ShelfSearchResultView(
            results: results,
            onOpenFolder: (String folderId) {
              _exitEdit();
              context.push('/folder/$folderId');
            },
            onOpenDeck: (String deckId) {
              _exitEdit();
              context.push('/deck/$deckId');
            },
            onOpenCard: (String deckId, String cardId) {
              _exitEdit();
              context.push('/deck/$deckId/card/$cardId');
            },
            onShowMore: () => ref.read(searchQueryProvider.notifier).showMore(),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(child: Text(AppStrings.deckDetailLoadFailed)),
        );
  }

  /// 首页网格：先文件夹、后未分类卡片集（`decisions-folders.md` §八）。
  Widget _buildGrid(BuildContext context, DeckListState state, List<FolderSummary> folders) {
    final List<Deck> decks = <Deck>[
      for (final Deck deck in state.decks)
        if (deck.folderId == null) deck,
    ];

    if (folders.isEmpty && decks.isEmpty) {
      return const EmptyStateView(
        key: ValueKey<String>('shelf_no_data'),
        icon: Icons.search_off,
        title: AppStrings.shelfEmptyTitle,
        subtitle: AppStrings.shelfEmptySubtitle,
      );
    }

    return ShelfGridView(
      tiles: <Widget>[
        for (int index = 0; index < folders.length; index++)
          _buildFolderTile(context, folders[index], index, folders),
        for (int index = 0; index < decks.length; index++)
          _buildDeckTile(context, decks[index], index, decks),
      ],
      overlay: state.loadingMore
          ? const LinearProgressIndicator(key: ValueKey<String>('shelf_loading_more'), minHeight: 2)
          : null,
    );
  }

  /// 文件夹格子：编辑态里可拖动排序，也能接住拖进来的卡片集。
  ///
  /// 结构在两种状态下保持一致（只是 accept 不同）：长按直接开拖时若重建整棵子树，
  /// 正在进行的拖动会被取消。
  Widget _buildFolderTile(
    BuildContext context,
    FolderSummary folder,
    int index,
    List<FolderSummary> folders,
  ) {
    return ShelfDropTarget(
      key: ValueKey<String>('folder_drop_${folder.id}'),
      // 拖进来的是卡片集 → 移进这个文件夹；是文件夹 → 两者换位（仅编辑态可落）。
      accept: (ShelfDragItem item) => _editing || _draggingIds.isNotEmpty,
      onDrop: (ShelfDragItem item) {
        if (item.isFolder) {
          _reorderFolderTo(item.id, index, folders);
        } else {
          _moveIntoFolder(item.ids, folder.id);
        }
      },
      child: DraggableShelfTile(
        item: ShelfDragItem.one(id: folder.id, kind: ShelfItemKind.folder),
        // 文件夹也是「方块」样式：与卡片集的封面方块一致，只是里面画文件夹图标。
        feedback: FolderDragFeedback(folderId: folder.id),
        longPress: !_editing,
        // 长按文件夹就等于「拿起它」：顺便进编辑态，松手没动也能停在编辑态。
        onDragStarted: () => _startDrag(<String>[folder.id]),
        onDragEnded: _endDrag,
        child: _withDragMask(
          folder.id,
          FolderTile(
            folderId: folder.id,
            name: folder.name,
            onTap: () {
              _exitEdit();
              context.push('/folder/${folder.id}');
            },
          ),
        ),
      ),
    );
  }

  /// 卡片集格子：可长按直接拖走，编辑态里点一下是多选。
  Widget _buildDeckTile(BuildContext context, Deck deck, int index, List<Deck> visible) {
    final ThemeData theme = Theme.of(context);
    final bool selected = _selectedDeckIds.contains(deck.id);
    final Widget tile = DeckTile(
      deckId: deck.id,
      title: deck.title,
      cardCount: deck.cardCount,
      color: deck.color,
      // 编辑态里点格子 = 选中/取消选中，不打开详情（免得拖到一半手滑跳走）。
      onTap: _editing
          ? () => _toggleDeckSelection(deck.id)
          : () {
              _exitEdit();
              context.push('/deck/${deck.id}');
            },
    );
    // 拖动被选中的那一张 = 拖动整批；拖没被选中的只拖它自己。
    final List<String> dragIds = selected && _selectedDeckIds.isNotEmpty
        ? <String>[
            for (final Deck item in visible)
              if (_selectedDeckIds.contains(item.id)) item.id,
          ]
        : <String>[deck.id];
    final List<Deck> dragDecks = <Deck>[
      for (final String id in dragIds)
        for (final Deck item in visible)
          if (item.id == id) item,
    ];
    return ShelfDropTarget(
      accept: (ShelfDragItem item) => (_editing || _draggingIds.isNotEmpty) && !item.isFolder,
      onDrop: (ShelfDragItem item) => _reorderTo(item.ids, index, visible),
      child: DraggableShelfTile(
        item: ShelfDragItem(ids: dragIds, kind: ShelfItemKind.deck),
        // 拖起来时手指上是一摞封面（多选就是选中的那几张叠在一起）。
        feedback: DeckStackDragFeedback(decks: dragDecks),
        longPress: !_editing,
        onDragStarted: () => _startDrag(dragIds),
        onDragEnded: _endDrag,
        child: Stack(
          children: <Widget>[
            tile,
            if (selected)
              Positioned(
                top: 4,
                left: 4,
                child: Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 20),
              ),
            if (_draggingIds.contains(deck.id))
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    key: const ValueKey<String>('deck_drag_mask'),
                    decoration: BoxDecoration(
                      // 拖起来时被带走的格子压黑，一眼看出「这一批正在被搬」。
                      color: theme.colorScheme.scrim.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 被带走的格子加一层黑色遮罩（拖动中才出现）。
  Widget _withDragMask(String id, Widget child) {
    if (!_draggingIds.contains(id)) {
      return child;
    }
    return Stack(
      children: <Widget>[
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ShelfTopBar extends StatelessWidget {
  const _ShelfTopBar({
    required this.searchController,
    required this.searchFocus,
    required this.hasKeyword,
    required this.onOpenDrawer,
    required this.onKeywordChanged,
    required this.onClearKeyword,
    required this.onCreate,
    required this.editing,
    required this.onDone,
    required this.selectedCount,
  });

  final TextEditingController searchController;

  /// 搜索框焦点：由页面持有，离开/返回时主动收起（见 didPushNext/didPopNext）。
  final FocusNode searchFocus;
  final bool hasKeyword;
  final VoidCallback onOpenDrawer;
  final ValueChanged<String> onKeywordChanged;
  final VoidCallback onClearKeyword;

  /// 「+」：非编辑态时的新建/导入入口。
  final VoidCallback onCreate;

  /// 编辑态。
  final bool editing;

  /// 退出编辑态。
  final VoidCallback onDone;

  /// 编辑态里选中的卡片集数量（拖动其中任意一个时整批一起动）。
  final int selectedCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: <Widget>[
          IconButton(
            key: const ValueKey<String>('shelf_menu_button'),
            tooltip: AppStrings.shelfMenuTooltip,
            onPressed: onOpenDrawer,
            icon: const Icon(Icons.menu),
          ),
          // 搜索框整体是一个圆角容器：放大镜 → 输入区。
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 10),
                  Icon(Icons.search, size: 18, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      key: const ValueKey<String>('shelf_search_field'),
                      controller: searchController,
                      focusNode: searchFocus,
                      onChanged: onKeywordChanged,
                      textInputAction: TextInputAction.search,
                      // 提示文字用 12 号、强制一行：整句「搜索文件夹，卡片集和卡片」
                      // 在 360dp 窄屏也要完整显示，不能被截断或折行。
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: AppStrings.searchHint,
                        hintMaxLines: 1,
                        hintStyle: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  if (hasKeyword)
                    IconButton(
                      key: const ValueKey<String>('shelf_search_clear'),
                      tooltip: AppStrings.actionClear,
                      onPressed: onClearKeyword,
                      icon: const Icon(Icons.close, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),
          ),
          // 编辑态里「+」的位置换成「完成」；选中了就先把数量说出来
          // （批量移动/删除都靠拖动，不再有「移动到文件夹」按钮）。
          if (editing) ...<Widget>[
            if (selectedCount > 0)
              Text(
                AppStrings.shelfEditSelected(selectedCount),
                key: const ValueKey<String>('shelf_edit_selected_count'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            TextButton(
              key: const ValueKey<String>('shelf_edit_done'),
              onPressed: onDone,
              child: const Text(AppStrings.shelfEditDone),
            ),
          ] else
            IconButton(
              key: const ValueKey<String>('shelf_create_button'),
              tooltip: AppStrings.shelfCreateTooltip,
              onPressed: onCreate,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
    );
  }
}

enum _AddAction { importDeck, importSampleDeck, createDeck, createFolder }
