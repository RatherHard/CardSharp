import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/network/page.dart';
import '../../decks/application/decks_controller.dart';
import '../domain/community_deck_state.dart';
import '../domain/community_repo.dart';
import '../domain/community_repo_card.dart';
import '../domain/community_repository.dart';
import 'community_repo_list_state.dart';
import 'use_cases/community_read_use_cases.dart';
import 'use_cases/download_repo_use_case.dart';
import 'use_cases/fetch_author_repos_use_case.dart';
import 'use_cases/publish_repo_use_case.dart';
import 'use_cases/push_repo_use_case.dart';
import 'use_cases/set_repo_star_use_case.dart';

export 'community_repo_list_state.dart' show CommunityRepoListState, communityUserIdProvider;

/// 社区用例；装配顺序与现有 `decks_controller.dart` 保持一致：
/// 先 watch 仓储端口，端口变化（换账号/测试覆盖）时用例随之重建。
final Provider<DownloadRepoUseCase> downloadRepoUseCaseProvider = Provider<DownloadRepoUseCase>(
  (Ref ref) => DownloadRepoUseCase(
    ref.watch(communityRepositoryProvider),
    ref.watch(importDeckUseCaseProvider),
  ),
);

final Provider<PublishRepoUseCase> publishRepoUseCaseProvider = Provider<PublishRepoUseCase>(
  (Ref ref) => PublishRepoUseCase(ref.watch(communityRepositoryProvider)),
);

final Provider<PushRepoUseCase> pushRepoUseCaseProvider = Provider<PushRepoUseCase>(
  (Ref ref) => PushRepoUseCase(ref.watch(communityRepositoryProvider)),
);

final Provider<FetchAuthorReposUseCase> fetchAuthorReposUseCaseProvider =
    Provider<FetchAuthorReposUseCase>(
      (Ref ref) => FetchAuthorReposUseCase(ref.watch(communityRepositoryProvider)),
    );

final Provider<SetRepoStarUseCase> setRepoStarUseCaseProvider = Provider<SetRepoStarUseCase>(
  (Ref ref) => SetRepoStarUseCase(ref.watch(communityRepositoryProvider)),
);

final Provider<FetchPlazaReposUseCase> fetchPlazaReposUseCaseProvider =
    Provider<FetchPlazaReposUseCase>(
      (Ref ref) => FetchPlazaReposUseCase(ref.watch(communityRepositoryProvider)),
    );
final Provider<FetchRepoUseCase> fetchRepoUseCaseProvider = Provider<FetchRepoUseCase>(
  (Ref ref) => FetchRepoUseCase(ref.watch(communityRepositoryProvider)),
);
final Provider<FetchRepoCardsUseCase> fetchRepoCardsUseCaseProvider =
    Provider<FetchRepoCardsUseCase>(
      (Ref ref) => FetchRepoCardsUseCase(ref.watch(communityRepositoryProvider)),
    );
final Provider<FetchStarredReposUseCase> fetchStarredReposUseCaseProvider =
    Provider<FetchStarredReposUseCase>(
      (Ref ref) => FetchStarredReposUseCase(ref.watch(communityRepositoryProvider)),
    );
final Provider<FetchViewerStateUseCase> fetchViewerStateUseCaseProvider =
    Provider<FetchViewerStateUseCase>(
      (Ref ref) => FetchViewerStateUseCase(ref.watch(communityRepositoryProvider)),
    );
final Provider<FetchDeckCommunityStateUseCase> fetchDeckCommunityStateUseCaseProvider =
    Provider<FetchDeckCommunityStateUseCase>(
      (Ref ref) => FetchDeckCommunityStateUseCase(ref.watch(communityRepositoryProvider)),
    );

/// 社区广场列表：首屏、加载更多、乐观 star。
class CommunityPlazaController extends AsyncNotifier<CommunityRepoListState> {
  @override
  Future<CommunityRepoListState> build() {
    // 换账号 / 换仓储时整页重拉，避免上一个用户的 star 状态被缓存。
    ref.watch(fetchPlazaReposUseCaseProvider);
    return _fetchFirstPage();
  }

  String? get _viewerId => ref.read(communityUserIdProvider);

  Future<CommunityRepoListState> _fetchFirstPage() async {
    final PagedResult<CommunityRepo> page = await ref.read(fetchPlazaReposUseCaseProvider)(
      viewerId: _viewerId,
    );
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
      final PagedResult<CommunityRepo> page = await ref.read(fetchPlazaReposUseCaseProvider)(
        cursor: current.nextCursor,
        viewerId: _viewerId,
      );
      final CommunityRepoListState? latest = state.value;
      if (latest == null) return;
      state = AsyncData(latest.withLoadingMore(false).append(page.items, cursor: page.nextCursor));
    } on Object {
      final CommunityRepoListState? latest = state.value;
      if (latest != null) state = AsyncData(latest.withLoadingMore(false));
    }
  }

  /// star 采用乐观更新：先改 UI，失败回滚（决策 §五 验收链路第 4 步）。
  /// 收藏 / 取消收藏：交给共享的 [CommunityStarController]，本页只负责找到这条仓库。
  ///
  /// 列表本身不再改状态——渲染时用覆盖层（见 [starViewOf]），所以各页同一帧一致。
  Future<void> toggleStar(String repoId) async {
    final List<CommunityRepo>? current = state.value?.repos;
    if (current == null) return;
    for (final CommunityRepo repo in current) {
      if (repo.id == repoId) {
        await ref.read(communityStarControllerProvider.notifier).toggle(repo);
        return;
      }
    }
  }
}

final AsyncNotifierProvider<CommunityPlazaController, CommunityRepoListState>
communityPlazaControllerProvider =
    AsyncNotifierProvider<CommunityPlazaController, CommunityRepoListState>(
      CommunityPlazaController.new,
    );

/// 我发布的仓库列表（「我的仓库」页；Star 列表见收藏页）。
final FutureProvider<List<CommunityRepo>> mineOwnReposProvider =
    FutureProvider<List<CommunityRepo>>((Ref ref) async {
      final String? userId = ref.watch(communityUserIdProvider);
      if (userId == null) return const <CommunityRepo>[];
      return ref.watch(fetchAuthorReposUseCaseProvider)(userId, viewerId: userId);
    });

/// 创作者主页（`/author/:authorId`）的数据源。
///
/// 与广场同一套写法：`viewerId` 用来算「我有没有收藏过」，行内星标走乐观更新。
final authorReposControllerProvider =
    AsyncNotifierProvider.family<AuthorReposController, List<CommunityRepo>, String>(
      AuthorReposController.new,
    );

class AuthorReposController extends AsyncNotifier<List<CommunityRepo>> {
  AuthorReposController(this.authorId);

  final String authorId;

  String? get _viewerId => ref.read(communityUserIdProvider);

  @override
  Future<List<CommunityRepo>> build() {
    // 换账号 / 换仓储时重拉，避免上一个用户的收藏状态被缓存。
    ref.watch(fetchAuthorReposUseCaseProvider);
    return ref.watch(fetchAuthorReposUseCaseProvider)(
      authorId,
      viewerId: ref.watch(communityUserIdProvider),
    );
  }

  Future<void> refresh() async {
    state = AsyncData(
      await ref.read(fetchAuthorReposUseCaseProvider)(authorId, viewerId: _viewerId),
    );
  }

  /// 行内星标：交给共享的 [CommunityStarController]（各页同一份状态，无延迟）。
  Future<void> toggleStar(String repoId) async {
    if (state.value == null) {
      await future;
    }
    final List<CommunityRepo>? current = state.value;
    if (current == null) return;
    for (final CommunityRepo repo in current) {
      if (repo.id == repoId) {
        await ref.read(communityStarControllerProvider.notifier).toggle(repo);
        return;
      }
    }
  }
}

final FutureProvider<List<CommunityRepo>> mineStarReposProvider =
    FutureProvider<List<CommunityRepo>>((Ref ref) async {
      final String? userId = ref.watch(communityUserIdProvider);
      if (userId == null) return const <CommunityRepo>[];
      return ref.watch(fetchStarredReposUseCaseProvider)(userId);
    });

/// 仓库详情 + 卡片快照 + 我的关系（是否 star、是否已添加到书架）。
final communityRepoDetailProvider = FutureProvider.family<CommunityRepo, String>((
  Ref ref,
  String repoId,
) {
  return ref.watch(fetchRepoUseCaseProvider)(repoId, viewerId: ref.watch(communityUserIdProvider));
});

final communityRepoCardsProvider = FutureProvider.family<List<CommunityRepoCard>, String>((
  Ref ref,
  String repoId,
) {
  return ref.watch(fetchRepoCardsUseCaseProvider)(repoId);
});

final communityViewerStateProvider = FutureProvider.family<CommunityViewerState, String>((
  Ref ref,
  String repoId,
) async {
  final String? userId = ref.watch(communityUserIdProvider);
  if (userId == null) return const CommunityViewerState(starred: false);
  return ref.watch(fetchViewerStateUseCaseProvider)(repoId, userId: userId);
});

/// 某个本地卡片集在社区里的状态（未推送 / 已上传 / 从社区下载的他人或自己仓库）。
///
/// 卡片集详情页据此显示状态行并决定按钮：发布到社区、推送更新，或（他人仓库）
/// 提示「只能提交 PR」。
final deckCommunityStateProvider = FutureProvider.family<CommunityDeckState, String>((
  Ref ref,
  String deckId,
) {
  final String? userId = ref.watch(communityUserIdProvider);
  if (userId == null) {
    return Future<CommunityDeckState>.value(const CommunityDeckState.unpublished());
  }
  return ref.watch(fetchDeckCommunityStateUseCaseProvider)(deckId, userId: userId);
});

/// 收藏状态的共享覆盖层：`repoId → (是否已收藏, 收藏数)`。
///
/// 为什么要有它：广场 / 作者页 / 详情页各自缓存仓库列表，若靠「失效 + 重读」同步，
/// 每次跨页都会先闪一下旧值。这里让所有页面读同一份覆盖值，切换后同帧一致。
///
/// 规则（务必保持）：
/// - 有覆盖就以覆盖为准（[starViewOf]），否则用仓库记录里的值；
/// - 覆盖只在当前会话有效：切换账号时 uild 重跑会清空；
/// - 写库失败时回滚该条覆盖，不留脏值。
class CommunityStarController extends Notifier<Map<String, ({bool starred, int count})>> {
  @override
  Map<String, ({bool starred, int count})> build() {
    // 换账号 -> 重建 -> 空表，避免上一个用户的收藏状态串到新账号。
    ref.watch(communityUserIdProvider);
    return const <String, ({bool starred, int count})>{};
  }

  /// 清空覆盖（列表整体刷新后，以库里为准）。
  void clear() => state = const <String, ({bool starred, int count})>{};

  Future<void> toggle(CommunityRepo repo) async {
    final String? userId = ref.read(communityUserIdProvider);
    // 自己的仓库不允许收藏（决策 D29）：用例层也会拒绝，这里先挡一层免得白跑。
    if (userId == null || repo.isOwnedBy(userId)) return;

    final ({bool starred, int count}) current = starViewOf(repo, state);
    final ({bool starred, int count}) next = (
      starred: !current.starred,
      count: current.count + (current.starred ? -1 : 1),
    );
    state = <String, ({bool starred, int count})>{...state, repo.id: next};
    try {
      await ref.read(setRepoStarUseCaseProvider)(
        repo.id,
        userId: userId,
        authorId: repo.authorId,
        starred: next.starred,
      );
      // 收藏页 / 我的仓库是按关系查出来的列表，只有它们需要重新查。
      ref.invalidate(mineStarReposProvider);
      ref.invalidate(mineOwnReposProvider);
    } on Object {
      final Map<String, ({bool starred, int count})> reverted =
          <String, ({bool starred, int count})>{...state}..remove(repo.id);
      state = reverted;
      rethrow;
    }
  }
}

final NotifierProvider<CommunityStarController, Map<String, ({bool starred, int count})>>
communityStarControllerProvider =
    NotifierProvider<CommunityStarController, Map<String, ({bool starred, int count})>>(
      CommunityStarController.new,
    );

/// 某条仓库的「显示用」收藏状态：有覆盖用覆盖，否则用仓库记录。
({bool starred, int count}) starViewOf(
  CommunityRepo repo,
  Map<String, ({bool starred, int count})> overrides,
) {
  return overrides[repo.id] ?? (starred: repo.starredByMe, count: repo.starCount);
}

/// 把覆盖套回仓库对象，方便各页统一读 starCount / starredByMe。
CommunityRepo applyStarOverride(
  CommunityRepo repo,
  Map<String, ({bool starred, int count})> overrides,
) {
  final ({bool starred, int count}) view = starViewOf(repo, overrides);
  if (view.starred == repo.starredByMe && view.count == repo.starCount) return repo;
  return repo.copyWith(starredByMe: view.starred, starCount: view.count);
}
