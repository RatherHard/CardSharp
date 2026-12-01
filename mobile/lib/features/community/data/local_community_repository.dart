import 'package:drift/drift.dart';

import '../../../core/network/page.dart';
import '../domain/community_repo.dart';
import '../domain/community_repository.dart';
import 'community_database.dart';

/// 基于 Drift 的社区仓储：读写跨账号共享库 `community_mock.db`。
///
/// star / 下载 / fork 三个计数都在查询时现算（`community_links` 与
/// `community_repos.forked_from_repo_id`），不在仓库行里冗余存，避免计数与关系表
/// 两张皮。
class LocalCommunityRepository implements CommunityRepository {
  LocalCommunityRepository(this._db);

  final CommunityDatabase _db;

  @override
  Future<PagedResult<CommunityRepo>> fetchRepos({String? cursor, int limit = 20}) async {
    final int offset = int.tryParse(cursor ?? '') ?? 0;
    final List<CommunityRepoRow> rows =
        await (_db.select(_db.communityRepos)
              ..where((CommunityRepos t) => t.deletedAt.isNull())
              ..orderBy(<OrderingTerm Function(CommunityRepos)>[
                (CommunityRepos t) => OrderingTerm.desc(t.updatedAt),
                (CommunityRepos t) => OrderingTerm.desc(t.createdAt),
              ])
              ..limit(limit, offset: offset))
            .get();

    final Expression<int> totalExpr = _db.communityRepos.id.count();
    final int total =
        (await (_db.selectOnly(_db.communityRepos)
                  ..addColumns(<Expression<Object>>[totalExpr])
                  ..where(_db.communityRepos.deletedAt.isNull()))
                .getSingle())
            .read(totalExpr) ??
        0;

    final List<CommunityRepo> repos = <CommunityRepo>[];
    for (final CommunityRepoRow row in rows) {
      repos.add(await _toRepo(row));
    }
    return PagedResult<CommunityRepo>(
      items: List<CommunityRepo>.unmodifiable(repos),
      nextCursor: offset + rows.length < total ? '${offset + rows.length}' : null,
    );
  }

  Future<CommunityRepo> _toRepo(CommunityRepoRow row) async {
    return CommunityRepo(
      id: row.id,
      authorId: row.authorId,
      authorName: row.authorName,
      title: row.title,
      description: row.description,
      color: row.color,
      cardCount: row.cardCount,
      version: row.version,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
      forkedFromRepoId: row.forkedFromRepoId,
      forkedFromVersion: row.forkedFromVersion,
      starCount: await _countLinks(row.id, 'star'),
      downloadCount: await _countLinks(row.id, 'download'),
      forkCount: await _countForks(row.id),
    );
  }

  Future<int> _countLinks(String repoId, String kind) async {
    final Expression<int> countExpr = _db.communityLinks.id.count();
    final int? count =
        (await (_db.selectOnly(_db.communityLinks)
                  ..addColumns(<Expression<Object>>[countExpr])
                  ..where(
                    _db.communityLinks.repoId.equals(repoId) & _db.communityLinks.kind.equals(kind),
                  ))
                .getSingle())
            .read(countExpr);
    return count ?? 0;
  }

  Future<int> _countForks(String repoId) async {
    final Expression<int> countExpr = _db.communityRepos.id.count();
    final int? count =
        (await (_db.selectOnly(_db.communityRepos)
                  ..addColumns(<Expression<Object>>[countExpr])
                  ..where(_db.communityRepos.forkedFromRepoId.equals(repoId)))
                .getSingle())
            .read(countExpr);
    return count ?? 0;
  }
}
