import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/network/page.dart';
import '../../../core/state/data_revision.dart';
import '../domain/deck.dart';
import '../domain/deck_import.dart';
import 'deck_list_state.dart';
import 'use_cases/create_deck_use_case.dart';
import 'use_cases/delete_deck_use_case.dart';
import 'use_cases/fetch_decks_use_case.dart';
import 'use_cases/import_deck_use_case.dart';
import 'use_cases/move_deck_to_folder_use_case.dart';
import 'use_cases/reorder_decks_use_case.dart';
import 'use_cases/restore_deck_use_case.dart';
import 'use_cases/update_deck_use_case.dart';

/// 用例注入点。状态层只依赖用例与 domain 接口，不出现任何 data 层实现
/// （`AGENTS.md` §2.1 分层约定；仓储端口声明在 `core/di/repository_providers.dart`）。
final fetchDecksUseCaseProvider = Provider<FetchDecksUseCase>(
  (Ref ref) => FetchDecksUseCase(ref.watch(deckRepositoryProvider)),
);
final createDeckUseCaseProvider = Provider<CreateDeckUseCase>(
  (Ref ref) => CreateDeckUseCase(ref.watch(deckRepositoryProvider)),
);
final deleteDeckUseCaseProvider = Provider<DeleteDeckUseCase>(
  (Ref ref) => DeleteDeckUseCase(ref.watch(deckRepositoryProvider)),
);
final restoreDeckUseCaseProvider = Provider<RestoreDeckUseCase>(
  (Ref ref) => RestoreDeckUseCase(ref.watch(deckRepositoryProvider)),
);
final updateDeckUseCaseProvider = Provider<UpdateDeckUseCase>(
  (Ref ref) => UpdateDeckUseCase(ref.watch(deckRepositoryProvider)),
);
final reorderDecksUseCaseProvider = Provider<ReorderDecksUseCase>(
  (Ref ref) => ReorderDecksUseCase(ref.watch(deckRepositoryProvider)),
);
final moveDeckToFolderUseCaseProvider = Provider<MoveDeckToFolderUseCase>(
  (Ref ref) => MoveDeckToFolderUseCase(ref.watch(deckRepositoryProvider)),
);

/// 导入用例需要同时用到卡片仓储，属于应用层编排（组合两个 feature 的 domain 接口）。
/// 这是本仓库唯一一处跨 feature 的 application 依赖，注释保留原因。
final importDeckUseCaseProvider = Provider<ImportDeckUseCase>(
  (Ref ref) =>
      ImportDeckUseCase(ref.watch(deckRepositoryProvider), ref.watch(cardRepositoryProvider)),
);

/// 书架列表状态。异步用 [AsyncNotifier]，页面用 `switch` 匹配 AsyncValue。
///
/// 状态类本身在 [DeckListState]（freezed 生成 `copyWith`，`docs/05` §6）。
final decksControllerProvider = AsyncNotifierProvider<DecksController, DeckListState>(
  DecksController.new,
);

class DecksController extends AsyncNotifier<DeckListState> {
  @override
  Future<DeckListState> build() {
    // watch 仓储：换登录账号会换本地库，仓储实例随之变化，书架必须整体重拉，
    // 否则会继续显示上一个账号的卡片集（provider 缓存串号）。
    ref.watch(deckRepositoryProvider);
    return _fetchFirstPage();
  }

  Future<DeckListState> _fetchFirstPage() async {
    final PagedResult<Deck> page = await ref.read(fetchDecksUseCaseProvider).call();
    return DeckListState(decks: page.items, nextCursor: page.nextCursor);
  }

  /// 滚动到底部时加载下一页。重复调用安全：正在加载或没有下一页时直接返回。
  Future<void> loadMore() async {
    final DeckListState? current = switch (state) {
      AsyncData<DeckListState>(:final DeckListState value) => value,
      _ => null,
    };
    if (current == null || !current.hasMore || current.loadingMore) {
      return;
    }
    state = AsyncData<DeckListState>(current.copyWith(loadingMore: true));
    try {
      final PagedResult<Deck> next = await ref
          .read(fetchDecksUseCaseProvider)
          .call(cursor: current.nextCursor);
      state = AsyncData<DeckListState>(
        DeckListState(decks: <Deck>[...current.decks, ...next.items], nextCursor: next.nextCursor),
      );
    } on Object {
      // 加载下一页失败不该清空已看到的内容，只把 loading 复位。
      state = AsyncData<DeckListState>(current.copyWith(loadingMore: false));
    }
  }

  /// 新建后整体重拉，保持「顺序由数据源决定」这条约定。
  Future<Deck> create(String title) async {
    final deck = await ref.read(createDeckUseCaseProvider).call(title: title);
    await _reload();
    return deck;
  }

  /// 删除卡片集：移入回收站，等用户恢复或（将来接后端后）彻底删除。
  ///
  /// **不清理本机封面副本**：卡片集在回收站期间仍要显示原来的封面，
  /// 恢复后也应原样带回来。清理封面只在「彻底删除」时做（本轮不做）。
  Future<void> delete(String id) async {
    await ref.read(deleteDeckUseCaseProvider).call(id);
    // 回收站计数/列表靠 dataRevisionProvider 感知，不在这里反向依赖 trash 层。
    ref.read(dataRevisionProvider.notifier).bump();
    await _reload();
  }

  /// 恢复回收站里的卡片集（随它一起被删的卡片会一起回来），然后整体重拉。
  Future<void> restore(String id) async {
    await ref.read(restoreDeckUseCaseProvider).call(id);
    ref.read(dataRevisionProvider.notifier).bump();
    await _reload();
  }

  /// 更新卡片集（局部字段），成功后整体重拉，保证列表里看到的是数据源的真实状态。
  /// 方法名不能叫 `update`：AsyncNotifier 已有一个同名成员，会构成非法重写。
  Future<Deck> updateDeck(String id, {String? title, String? description, String? color}) async {
    final Deck updated = await ref
        .read(updateDeckUseCaseProvider)
        .call(id, title: title, description: description, color: color);
    await _reload();
    return updated;
  }

  /// 保存拖动后的顺序，然后整体重拉：顺序以数据源为准，界面不自己留一份。
  Future<void> reorder(List<String> orderedIds) async {
    await ref.read(reorderDecksUseCaseProvider).call(orderedIds);
    await _reload();
  }

  /// 把卡片集移进文件夹 / 移回首页（[folderId] 为 null），然后整体重拉。
  Future<void> moveToFolder(String deckId, String? folderId) async {
    await ref.read(moveDeckToFolderUseCaseProvider).call(deckId, folderId);
    await _reload();
  }

  /// 批量移进同一个文件夹（多选后「移动到文件夹」）。
  ///
  /// 逐条调用、最后统一重拉：条数不多，换来的是「哪条失败都能定位」。
  Future<void> moveManyToFolder(Iterable<String> deckIds, String folderId) async {
    final MoveDeckToFolderUseCase useCase = ref.read(moveDeckToFolderUseCaseProvider);
    for (final String id in deckIds) {
      await useCase.call(id, folderId);
    }
    await _reload();
  }

  Future<void> _reload() async {
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  /// 导入一份卡片集（含卡片），成功后整体重拉。
  Future<Deck> importDeck(DeckImport data) async {
    final Deck deck = await ref.read(importDeckUseCaseProvider).call(data);
    await _reload();
    return deck;
  }
}
