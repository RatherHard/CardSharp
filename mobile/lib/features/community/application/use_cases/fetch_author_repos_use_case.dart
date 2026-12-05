import '../../domain/community_repo.dart';
import '../../domain/community_repository.dart';

/// 取某个作者发布过的仓库（创作者主页用；「我的仓库」只是作者为当前用户的情形）。
final class FetchAuthorReposUseCase {
  const FetchAuthorReposUseCase(this._community);

  final CommunityRepository _community;

  Future<List<CommunityRepo>> call(String authorId, {String? viewerId}) {
    return _community.fetchReposByAuthor(authorId, viewerId: viewerId);
  }
}
