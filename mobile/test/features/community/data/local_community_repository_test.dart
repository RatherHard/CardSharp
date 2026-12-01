import 'package:cardsharp/core/network/page.dart';
import 'package:cardsharp/features/community/data/community_database.dart';
import 'package:cardsharp/features/community/data/local_community_repository.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 广场仓储的查询口径：软删过滤、更新时间倒序、star/下载/fork 现算、游标分页。
void main() {
  late CommunityDatabase db;
  late LocalCommunityRepository repository;

  setUp(() {
    db = CommunityDatabase(NativeDatabase.memory(), withPlaceholderRepos: false);
    repository = LocalCommunityRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertRepo({
    required String id,
    String authorId = 'community-test1',
    String title = '示例仓库',
    int updatedAt = 0,
    String? forkedFromRepoId,
    int? deletedAt,
  }) async {
    await db
        .into(db.communityRepos)
        .insert(
          CommunityReposCompanion.insert(
            id: id,
            authorId: authorId,
            authorName: authorId,
            title: title,
            description: '简介',
            color: const Value<String>('#10B981'),
            cardCount: const Value<int>(3),
            forkedFromRepoId: Value<String?>(forkedFromRepoId),
            createdAt: updatedAt,
            updatedAt: updatedAt,
            deletedAt: Value<int?>(deletedAt),
          ),
        );
  }

  Future<void> insertLink({
    required String id,
    required String repoId,
    String userId = 'test',
    String kind = 'star',
  }) async {
    await db
        .into(db.communityLinks)
        .insert(
          CommunityLinksCompanion.insert(
            id: id,
            repoId: repoId,
            userId: userId,
            kind: kind,
            createdAt: 0,
          ),
        );
  }

  test('列表按更新时间倒序，star / 下载 / fork 计数现算', () async {
    await insertRepo(id: 'repo-a', title: '早发布的仓库', updatedAt: 100);
    await insertRepo(id: 'repo-b', title: '刚更新的仓库', updatedAt: 200);
    await insertLink(id: 'l1', repoId: 'repo-a', userId: 'test', kind: 'star');
    await insertLink(id: 'l2', repoId: 'repo-a', userId: 'community-test2', kind: 'star');
    await insertLink(id: 'l3', repoId: 'repo-a', userId: 'test', kind: 'download');
    // 有人 fork 了 repo-a：fork 数按「谁的 forkedFromRepoId 指向它」现算。
    await insertRepo(id: 'repo-a-fork', forkedFromRepoId: 'repo-a', updatedAt: 300);

    final PagedResult<CommunityRepo> page = await repository.fetchRepos();

    expect(page.items.map((CommunityRepo repo) => repo.id), <String>[
      'repo-a-fork',
      'repo-b',
      'repo-a',
    ]);
    final CommunityRepo fork = page.items.first;
    expect(fork.forkedFromRepoId, 'repo-a');
    final CommunityRepo a = page.items.last;
    expect(a.starCount, 2);
    expect(a.downloadCount, 1);
    expect(a.forkCount, 1);
    expect(a.cardCount, 3);
    expect(a.authorName, 'community-test1');
    expect(page.items[1].starCount, 0);
    expect(page.nextCursor, isNull);
  });

  test('游标分页：limit 2 时两页取完，下一页游标为空', () async {
    for (int i = 0; i < 3; i++) {
      await insertRepo(id: 'repo-$i', title: '仓库$i', updatedAt: i * 10);
    }

    final PagedResult<CommunityRepo> first = await repository.fetchRepos(limit: 2);
    expect(first.items.map((CommunityRepo repo) => repo.id), <String>['repo-2', 'repo-1']);
    expect(first.nextCursor, '2');

    final PagedResult<CommunityRepo> second = await repository.fetchRepos(
      cursor: first.nextCursor,
      limit: 2,
    );
    expect(second.items.map((CommunityRepo repo) => repo.id), <String>['repo-0']);
    expect(second.nextCursor, isNull);
  });

  test('软删的仓库不出现在广场', () async {
    await insertRepo(id: 'repo-live', title: '在架仓库', updatedAt: 10);
    await insertRepo(id: 'repo-deleted', title: '已删仓库', updatedAt: 20, deletedAt: 30);

    final PagedResult<CommunityRepo> page = await repository.fetchRepos();

    expect(page.items.map((CommunityRepo repo) => repo.id), <String>['repo-live']);
  });
}
