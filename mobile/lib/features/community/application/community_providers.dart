import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/network/page.dart';
import '../../decks/application/decks_controller.dart';
import '../domain/community_repo.dart';
import '../domain/community_repo_card.dart';
import '../domain/community_repository.dart';
import 'community_repo_list_state.dart';
import 'use_cases/download_repo_use_case.dart';
import 'use_cases/fork_repo_use_case.dart';
import 'use_cases/publish_repo_use_case.dart';
import 'use_cases/push_repo_use_case.dart';

export 'community_repo_list_state.dart' show CommunityRepoListState, communityUserIdProvider;

/// 社区四个用例；装配顺序与现有 `decks_controller.dart` 保持一致：
/// 先 watch 仓储端口，端口变化（换账号/测试覆盖）时用例随之重建。
final Provider<DownloadRepoUseCase> downloadRepoUseCaseProvider = Provider<DownloadRepoUseCase>(
  (Ref ref) => DownloadRepoUseCase(
    ref.watch(communityRepositoryProvider),
    ref.watch(importDeckUseCaseProvider),
  ),
);

final Provider<ForkRepoUseCase> forkRepoUseCaseProvider = Provider<ForkRepoUseCase>(
  (Ref ref) =>
      ForkRepoUseCase(ref.watch(communityRepositoryProvider), ref.watch(importDeckUseCaseProvider)),
);

final Provider<PublishRepoUseCase> publishRepoUseCaseProvider = Provider<PublishRepoUseCase>(
  (Ref ref) => PublishRepoUseCase(ref.watch(communityRepositoryProvider)),
);

final Provider<PushRepoUseCase> pushRepoUseCaseProvider = Provider<PushRepoUseCase>(
  (Ref ref) => PushRepoUseCase(ref.watch(communityRepositoryProvider)),
);

/// 社区广场列表：首屏、加载更多、乐观 star。
class CommunityPlazaController extends AsyncNotifier<CommunityRepoListState> {
  @override
  Future<CommunityRepoListState> build() {
    // 换账号 / 换仓储时整页重拉，避免上一个用户的 star 状态被缓存。
    ref.watch(communityRepositoryProvider);
    return _fetchFirstPage();
  }

  String? get _viewerId => ref.read(communityUserIdProvider);

  Future<CommunityRepoListState> _fetchFirstPage() async {
    final PagedResult<CommunityRepo> page = await ref
        .read(communityRepositoryProvider)
        .fetchRepos(viewerId: _viewerId);
    return CommunityRepoListState(repos: page.items, nextCursor: page.nextCursor);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> loadMore() async {
    final CommunityRepoListState? current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.withLoadingMore(true));
    try {
      final PagedResult<CommunityRepo> page = await ref
          .read(communityRepositoryProvider)
          .fetchRepos(cursor: current.nextCursor, viewerId: _viewerId);
      final CommunityRepoListState? latest = state.value;
      if (latest == null) return;
      state = AsyncData(latest.withLoadingMore(false).append(page.items, cursor: page.nextCursor));
    } on Object {
      final CommunityRepoListState? latest = state.value;
      if (latest != null) state = AsyncData(latest.withLoadingMore(false));
    }
  }

  /// star 采用乐观更新：先改 UI，失败回滚（决策 §五 验收链路第 4 步）。
  Future<void> toggleStar(String repoId) async {
    final CommunityRepoListState? current = state.value;
    final String? userId = _viewerId;
    if (current == null || userId == null) return;
    CommunityRepo? target;
    for (final CommunityRepo repo in current.repos) {
      if (repo.id == repoId) {
        target = repo;
        break;
      }
    }
    if (target == null || target.authorId == userId) return;
    final bool starred = !target.starredByMe;
    final CommunityRepo optimistic = target.copyWith(
      starredByMe: starred,
      starCount: target.starCount + (starred ? 1 : -1),
    );
    state = AsyncData(current.replaceRepo(optimistic));
    try {
      final CommunityRepo updated = await ref
          .read(communityRepositoryProvider)
          .setStar(repoId, userId: userId, starred: starred);
      final CommunityRepoListState? latest = state.value;
      if (latest != null) state = AsyncData(latest.replaceRepo(updated));
      ref.invalidate(mineStarReposProvider);
    } on Object {
      final CommunityRepoListState? latest = state.value;
      if (latest != null) state = AsyncData(latest.replaceRepo(target));
      rethrow;
    }
  }
}

final AsyncNotifierProvider<CommunityPlazaController, CommunityRepoListState>
communityPlazaControllerProvider =
    AsyncNotifierProvider<CommunityPlazaController, CommunityRepoListState>(
      CommunityPlazaController.new,
    );

/// 「我的社区」三段列表。
final FutureProvider<List<CommunityRepo>> mineOwnReposProvider =
    FutureProvider<List<CommunityRepo>>((Ref ref) async {
      final String? userId = ref.watch(communityUserIdProvider);
      if (userId == null) return const <CommunityRepo>[];
      return ref.watch(communityRepositoryProvider).fetchOwnedRepos(userId, viewerId: userId);
    });

final FutureProvider<List<CommunityRepo>> mineForkReposProvider =
    FutureProvider<List<CommunityRepo>>((Ref ref) async {
      final String? userId = ref.watch(communityUserIdProvider);
      if (userId == null) return const <CommunityRepo>[];
      return ref.watch(communityRepositoryProvider).fetchForkedRepos(userId, viewerId: userId);
    });

final FutureProvider<List<CommunityRepo>> mineStarReposProvider =
    FutureProvider<List<CommunityRepo>>((Ref ref) async {
      final String? userId = ref.watch(communityUserIdProvider);
      if (userId == null) return const <CommunityRepo>[];
      return ref.watch(communityRepositoryProvider).fetchStarredRepos(userId);
    });

/// 仓库详情 + 卡片快照 + 我的关系（是否 star、是否已下载）。
final communityRepoDetailProvider = FutureProvider.family<CommunityRepo, String>((
  Ref ref,
  String repoId,
) {
  return ref
      .watch(communityRepositoryProvider)
      .fetchRepo(repoId, viewerId: ref.watch(communityUserIdProvider));
});

final communityRepoCardsProvider = FutureProvider.family<List<CommunityRepoCard>, String>((
  Ref ref,
  String repoId,
) {
  return ref.watch(communityRepositoryProvider).fetchRepoCards(repoId);
});

final communityViewerStateProvider = FutureProvider.family<CommunityViewerState, String>((
  Ref ref,
  String repoId,
) async {
  final String? userId = ref.watch(communityUserIdProvider);
  if (userId == null) return const CommunityViewerState(starred: false);
  return ref.watch(communityRepositoryProvider).fetchViewerState(repoId, userId: userId);
});

/// 某个本地卡片集已发布到社区的仓库（未发布 / 不是自己发布时返回 null）。
///
/// 卡片集详情页据此决定按钮文案：「发布到社区」还是「推送更新」。
final publishedRepoForDeckProvider = FutureProvider.family<CommunityRepo?, String>((
  Ref ref,
  String deckId,
) async {
  final String? userId = ref.watch(communityUserIdProvider);
  if (userId == null) return null;
  final CommunityRepo? repo = await ref
      .watch(communityRepositoryProvider)
      .findRepoBySourceDeckId(deckId);
  if (repo == null || repo.authorId != userId) return null;
  return repo;
});
