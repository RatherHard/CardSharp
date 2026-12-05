import '../../../../core/network/page.dart';
import '../../domain/community_deck_state.dart';
import '../../domain/community_repo.dart';
import '../../domain/community_repo_card.dart';
import '../../domain/community_repository.dart';

// 社区读路径的用例：一层薄壳，只为让状态层不直接依赖仓储
// （`AGENTS.md`「控制器只经 UseCase 取数」）。

final class FetchPlazaReposUseCase {
  const FetchPlazaReposUseCase(this._community);

  final CommunityRepository _community;

  /// 广场列表：按「更新于」倒序分页；[viewerId] 用来顺带算收藏状态。
  Future<PagedResult<CommunityRepo>> call({String? cursor, String? viewerId}) =>
      _community.fetchRepos(cursor: cursor, viewerId: viewerId);
}

final class FetchRepoUseCase {
  const FetchRepoUseCase(this._community);

  final CommunityRepository _community;

  Future<CommunityRepo> call(String repoId, {String? viewerId}) =>
      _community.fetchRepo(repoId, viewerId: viewerId);
}

final class FetchRepoCardsUseCase {
  const FetchRepoCardsUseCase(this._community);

  final CommunityRepository _community;

  Future<List<CommunityRepoCard>> call(String repoId) => _community.fetchRepoCards(repoId);
}

final class FetchStarredReposUseCase {
  const FetchStarredReposUseCase(this._community);

  final CommunityRepository _community;

  Future<List<CommunityRepo>> call(String userId) => _community.fetchStarredRepos(userId);
}

final class FetchViewerStateUseCase {
  const FetchViewerStateUseCase(this._community);

  final CommunityRepository _community;

  Future<CommunityViewerState> call(String repoId, {required String userId}) =>
      _community.fetchViewerState(repoId, userId: userId);
}

final class FetchDeckCommunityStateUseCase {
  const FetchDeckCommunityStateUseCase(this._community);

  final CommunityRepository _community;

  Future<CommunityDeckState> call(String deckId, {required String userId}) =>
      _community.fetchDeckState(deckId, userId: userId);
}
