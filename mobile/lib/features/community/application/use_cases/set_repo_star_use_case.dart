import '../../domain/community_repo.dart';
import '../../domain/community_repository.dart';

/// 收藏 / 取消收藏一个仓库，返回计数已重算的仓库。
///
/// 创作者主页的行内星标也走它，行为与广场一致（决策 D6：自己的仓库同样可收藏）。
final class SetRepoStarUseCase {
  const SetRepoStarUseCase(this._community);

  final CommunityRepository _community;

  /// [authorId] 是仓库作者：作者本人调用直接拒绝（防别的入口绕过界面隐藏）。
  Future<CommunityRepo> call(
    String repoId, {
    required String userId,
    required String authorId,
    required bool starred,
  }) {
    if (userId == authorId) {
      throw const CommunityException(CommunityFailure.selfStar);
    }
    return _community.setStar(repoId, userId: userId, starred: starred);
  }
}
