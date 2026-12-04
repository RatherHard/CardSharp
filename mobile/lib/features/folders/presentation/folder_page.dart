import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/router/route_observer.dart';
import '../../../shared/widgets/list_state_views.dart';
import '../../decks/application/deck_list_state.dart';
import '../../decks/application/decks_controller.dart';
import '../../decks/domain/deck.dart';
import '../../decks/presentation/widgets/deck_cover.dart';
import '../../decks/presentation/widgets/deck_drag.dart';
import '../../decks/presentation/widgets/shelf_grid.dart';
import '../../search/application/search_controller.dart';
import '../../search/domain/search_limits.dart';
import '../../search/domain/search_results.dart';
import '../../search/presentation/search_results_view.dart';
import '../application/folders_controller.dart';
import '../domain/folder_repository.dart';
import 'widgets/folder_move_picker.dart';

/// 文件夹页：显示这个文件夹下的卡片集（`decisions-folders.md` F6）。
///
/// 和首页一样的编辑态与搜索：长按进编辑态后可拖动换位、拖到垃圾桶删除、
/// 拖到「移动」区弹选择框（首页或其他文件夹）；顶部搜索框只搜本文件夹的卡片集与卡片。
class FolderPage extends ConsumerStatefulWidget {
  const FolderPage({required this.folderId, super.key});

  final String folderId;

  @override
  ConsumerState<FolderPage> createState() => _FolderPageState();
}

class _FolderPageState extends ConsumerState<FolderPage> with RouteAware {
  /// 本页搜索：关键字与翻页上限（与首页各自独立，互不干扰）。
  final TextEditingController _searchController = TextEditingController();

  /// 搜索框焦点：离开/返回时主动收起，避免返回时键盘自己弹出来。
  final FocusNode _searchFocus = FocusNode();
  String _keyword = '';
  int _searchLimit = kSearchHitLimit;

  bool _editing = false;
  final Set<String> _selectedDeckIds = <String>{};

  /// 正在被拖走的卡片集：拖动期间压黑，松手清空。
  final Set<String> _draggingIds = <String>{};

  /// 是否已经挂到 `shelfRouteObserver`（避免重复订阅）。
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

  /// 有别的页面压到本页上面：退出编辑态，并收起搜索框焦点。
  @override
  void didPushNext() {
    _exitEdit();
    _searchFocus.unfocus();
  }

  /// 从别的页面返回：再收一次焦点。
  @override
  void didPopNext() => _searchFocus.unfocus();

  @override
  void dispose() {
    if (_routeSubscribed) {
      shelfRouteObserver.unsubscribe(this);
    }
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool get _searching => _keyword.trim().isNotEmpty;

  void _onKeywordChanged(String value) {
    setState(() {
      _keyword = value;
      _searchLimit = kSearchHitLimit;
      // 一开口搜索就退出编辑态：投放区在搜索时是隐藏的，留着编辑态只会让人困惑。
      if (value.trim().isNotEmpty) {
        _editing = false;
        _selectedDeckIds.clear();
      }
    });
  }

  void _clearKeyword() {
    _searchController.clear();
    setState(() {
      _keyword = '';
      _searchLimit = kSearchHitLimit;
    });
  }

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

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  /// 在文件夹内换位：整批（选中的那些）插到落点位置，然后存下来。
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

  /// 拖到「移动」区：弹选择框（首页 + 其他文件夹），选哪就移到哪。
  Future<void> _moveByPicker(List<String> deckIds) async {
    final List<FolderSummary> folders =
        ref.read(folderListProvider).value ?? const <FolderSummary>[];
    final MoveTarget? target = await pickMoveTarget(
      context,
      folders: folders,
      excludeFolderId: widget.folderId,
    );
    if (target == null || !mounted) {
      return;
    }
    try {
      if (target.isHome) {
        for (final String id in deckIds) {
          await ref.read(decksControllerProvider.notifier).moveToFolder(id, null);
        }
      } else {
        await ref
            .read(decksControllerProvider.notifier)
            .moveManyToFolder(deckIds, target.folderId!);
      }
      if (!mounted) {
        return;
      }
      setState(() => _selectedDeckIds.removeAll(deckIds));
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStrings.folderMoveDone)));
    } on Object {
      _showError(AppStrings.shelfMoveFailed);
    }
  }

  Future<void> _trashDecks(List<String> deckIds) async {
    try {
      for (final String id in deckIds) {
        await ref.read(decksControllerProvider.notifier).delete(id);
      }
      if (mounted) {
        setState(() => _selectedDeckIds.removeAll(deckIds));
      }
    } on Object {
      _showError(AppStrings.shelfDeleteFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<FolderSummary>> foldersAsync = ref.watch(folderListProvider);
    final AsyncValue<DeckListState> decksAsync = ref.watch(decksControllerProvider);

    String? name;
    for (final FolderSummary folder in foldersAsync.value ?? const <FolderSummary>[]) {
      if (folder.id == widget.folderId) {
        name = folder.name;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(name ?? AppStrings.folderDefaultTitle),
        centerTitle: false,
        actions: <Widget>[
          if (_editing) ...<Widget>[
            if (_selectedDeckIds.isNotEmpty)
              Text(
                AppStrings.shelfEditSelected(_selectedDeckIds.length),
                key: const ValueKey<String>('folder_edit_selected_count'),
              ),
            TextButton(
              key: const ValueKey<String>('folder_edit_done'),
              onPressed: _exitEdit,
              child: const Text(AppStrings.shelfEditDone),
            ),
          ],
        ],
      ),
      body: Column(
        children: <Widget>[
          _FolderSearchBar(
            controller: _searchController,
            focusNode: _searchFocus,
            hasKeyword: _searching,
            onChanged: _onKeywordChanged,
            onClear: _clearKeyword,
          ),
          // 编辑态：顶部「移动」（弹选择框），底部垃圾桶。
          if ((_editing || _draggingIds.isNotEmpty) && !_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: DragActionZone(
                key: const ValueKey<String>('folder_edit_move_zone'),
                icon: Icons.drive_file_move_outline,
                label: AppStrings.folderMoveZoneHint,
                onAccept: (ShelfDragItem item) {
                  if (!item.isFolder) {
                    _moveByPicker(item.ids);
                  }
                },
              ),
            ),
          Expanded(
            // 拖东西时整块网格轻轻缩一下并压暗，松手弹回来。
            child: AnimatedScale(
              scale: _draggingIds.isEmpty ? 1 : 0.97,
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              child: AnimatedOpacity(
                opacity: _draggingIds.isEmpty ? 1 : 0.9,
                duration: const Duration(milliseconds: 160),
                child: _searching
                    ? _buildSearchResults()
                    : _buildBody(decksAsync, found: name != null, loaded: foldersAsync.hasValue),
              ),
            ),
          ),
          if ((_editing || _draggingIds.isNotEmpty) && !_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: DragActionZone(
                key: const ValueKey<String>('folder_edit_trash'),
                icon: Icons.delete_outline,
                label: AppStrings.shelfEditTrashHint,
                danger: true,
                onAccept: (ShelfDragItem item) {
                  if (!item.isFolder) {
                    _trashDecks(item.ids);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    final FolderSearchArgs args = (
      folderId: widget.folderId,
      keyword: _keyword,
      hitLimit: _searchLimit,
    );
    return ref
        .watch(folderSearchResultsProvider(args))
        .when(
          data: (FolderSearchResults results) => FolderSearchResultView(
            results: results,
            onOpenDeck: (String deckId) {
              _exitEdit();
              context.push('/deck/$deckId');
            },
            onOpenCard: (String deckId, String cardId) {
              _exitEdit();
              context.push('/deck/$deckId/card/$cardId');
            },
            onShowMore: () => setState(() => _searchLimit += kSearchHitLimit),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(child: Text(AppStrings.deckDetailLoadFailed)),
        );
  }

  Widget _buildBody(
    AsyncValue<DeckListState> decksAsync, {
    required bool found,
    required bool loaded,
  }) {
    // 文件夹列表已经拿到、里面却没有这个 id：多半是刚被删掉（或换了账号）。
    if (loaded && !found) {
      return const EmptyStateView(
        key: ValueKey<String>('folder_not_found'),
        icon: Icons.folder_off_outlined,
        title: AppStrings.folderNotFound,
      );
    }

    return switch (decksAsync) {
      AsyncData<DeckListState>(:final DeckListState value) => _buildGrid(value),
      AsyncError<DeckListState>() => ErrorStateView(
        key: const ValueKey<String>('folder_error_state'),
        title: AppStrings.folderLoadErrorTitle,
        retryKey: 'folder_retry_button',
        onRetry: () => ref.invalidate(decksControllerProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }

  Widget _buildGrid(DeckListState state) {
    final List<Deck> decks = <Deck>[
      for (final Deck deck in state.decks)
        if (deck.folderId == widget.folderId) deck,
    ];

    if (decks.isEmpty) {
      return const EmptyStateView(
        key: ValueKey<String>('folder_empty_state'),
        icon: Icons.folder_open_outlined,
        title: AppStrings.folderEmptyTitle,
      );
    }

    return ShelfGridView(
      tiles: <Widget>[
        for (int index = 0; index < decks.length; index++)
          _buildDeckTile(decks[index], index, decks),
      ],
      overlay: state.loadingMore
          ? const LinearProgressIndicator(
              key: ValueKey<String>('folder_loading_more'),
              minHeight: 2,
            )
          : null,
    );
  }

  Widget _buildDeckTile(Deck deck, int index, List<Deck> visible) {
    final ThemeData theme = Theme.of(context);
    final bool selected = _selectedDeckIds.contains(deck.id);
    final Widget tile = DeckTile(
      deckId: deck.id,
      title: deck.title,
      cardCount: deck.cardCount,
      color: deck.color,
      onTap: _editing
          ? () => _toggleDeckSelection(deck.id)
          : () {
              _exitEdit();
              context.push('/deck/${deck.id}');
            },
    );
    // 拖被选中的那一张 = 拖整批；拖没被选中的只拖它自己。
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
                      // 被带走的格子压黑，一眼看出「这一批正在被搬」。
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
}

/// 文件夹页的搜索栏：与首页同一个样式（圆角容器 + 放大镜 + 输入区）。
class _FolderSearchBar extends StatelessWidget {
  const _FolderSearchBar({
    required this.controller,
    required this.focusNode,
    required this.hasKeyword,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasKeyword;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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
                key: const ValueKey<String>('folder_search_field'),
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                // 提示单行 + 12 号：窄屏也要完整显示，不折行。
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: AppStrings.searchFolderHint,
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
                key: const ValueKey<String>('folder_search_clear'),
                tooltip: AppStrings.actionClear,
                onPressed: onClear,
                icon: const Icon(Icons.close, size: 18),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ),
    );
  }
}
