import 'package:cardsharp/core/network/page.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/community/data/community_database.dart';
import 'package:cardsharp/features/community/data/local_community_repository.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/domain/community_repo_card.dart';
import 'package:cardsharp/features/community/domain/community_repo_draft.dart';
import 'package:cardsharp/features/community/domain/community_repository.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 广场仓储的查询口径：软删过滤、更新时间倒序、star/下载/fork 现算、游标分页，
/// 以及发布 / 推送 / fork / 收藏 / 下载这些写路径。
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
    String? localDeckId,
  }) async {
    await db
        .into(db.communityLinks)
        .insert(
          CommunityLinksCompanion.insert(
            id: id,
            repoId: repoId,
            userId: userId,
            kind: kind,
            localDeckId: Value<String?>(localDeckId),
            createdAt: 0,
          ),
        );
  }

  CommunityRepoDraft draft({
    String authorId = 'community-test1',
    String title = 'N2 核心词汇 · 环境篇',
    String sourceDeckId = 'local-deck-1',
  }) {
    return CommunityRepoDraft(
      authorId: authorId,
      authorName: authorId,
      title: title,
      description: '日语项目备考用。',
      color: '#10B981',
      cardType: 'memory',
      config: const <String, dynamic>{},
      sourceDeckId: sourceDeckId,
      cards: <CardFields>[
        const CardFields(plaintext: '環境', ciphertext: 'かんきょう'),
        const CardFields(plaintext: '資源', ciphertext: 'しげん'),
      ],
    );
  }

  group('只读口径', () {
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
  });

  group('发布与推送', () {
    test('发布后进入「我的仓库」、卡数正确、按 sourceDeckId 能反查', () async {
      final CommunityRepo repo = await repository.publishRepo(draft());

      final List<CommunityRepo> owned = await repository.fetchOwnedRepos('community-test1');
      expect(owned.map((CommunityRepo item) => item.id), <String>[repo.id]);
      expect(owned.single.title, 'N2 核心词汇 · 环境篇');
      expect(owned.single.cardCount, 2);
      expect(owned.single.version, 1);

      final List<CommunityRepoCard> cards = await repository.fetchRepoCards(repo.id);
      expect(cards.map((CommunityRepoCard item) => item.fields.plaintext), <String>['環境', '資源']);

      expect((await repository.findRepoBySourceDeckId('local-deck-1'))?.id, repo.id);
    });

    test('同一个本地卡片集重复发布会被拒绝', () async {
      await repository.publishRepo(draft());

      await expectLater(
        repository.publishRepo(draft()),
        throwsA(
          isA<CommunityException>().having(
            (CommunityException error) => error.failure,
            'failure',
            CommunityFailure.alreadyPublished,
          ),
        ),
      );
    });

    test('推送更新：版本号 +1、卡片整集替换', () async {
      final CommunityRepo repo = await repository.publishRepo(draft());
      final CommunityRepo pushed = await repository.pushRepo(
        repo.id,
        authorId: 'community-test1',
        title: 'N2 核心词汇 · 环境篇（改）',
        description: '改过的简介',
        color: '#F59E0B',
        cardType: 'memory',
        config: const <String, dynamic>{'k': 1},
        cards: <CardFields>[const CardFields(plaintext: '汚染', ciphertext: 'おせん')],
      );

      expect(pushed.version, 2);
      expect(pushed.title, 'N2 核心词汇 · 环境篇（改）');
      expect(pushed.cardCount, 1);
      final List<CommunityRepoCard> cards = await repository.fetchRepoCards(repo.id);
      expect(cards.map((CommunityRepoCard item) => item.fields.plaintext), <String>['汚染']);
    });

    test('不是作者不能推送', () async {
      final CommunityRepo repo = await repository.publishRepo(draft());

      await expectLater(
        repository.pushRepo(
          repo.id,
          authorId: 'test',
          title: 'x',
          description: '',
          color: '',
          cardType: 'memory',
          config: const <String, dynamic>{},
          cards: const <CardFields>[],
        ),
        throwsA(
          isA<CommunityException>().having(
            (CommunityException error) => error.failure,
            'failure',
            CommunityFailure.notAuthor,
          ),
        ),
      );
    });
  });

  group('fork / 收藏 / 下载', () {
    test('fork 复制卡片并记下来源，原仓库 fork 数 +1', () async {
      final CommunityRepo origin = await repository.publishRepo(draft());

      final CommunityRepo forked = await repository.forkRepo(
        origin.id,
        newAuthorId: 'community-test2',
        newAuthorName: 'community-test2',
      );

      expect(forked.forkedFromRepoId, origin.id);
      expect(forked.forkedFromVersion, 1);
      expect(forked.authorId, 'community-test2');
      expect(forked.cardCount, 2);
      expect(forked.id, isNot(origin.id));

      final List<CommunityRepoCard> forkCards = await repository.fetchRepoCards(forked.id);
      expect(forkCards.map((CommunityRepoCard item) => item.fields.plaintext), <String>[
        '環境',
        '資源',
      ]);

      final CommunityRepo freshOrigin = await repository.fetchRepo(origin.id);
      expect(freshOrigin.forkCount, 1);
      // fork 副本不出现在「我的仓库（原创）」，只在「我 fork 的」里。
      expect(await repository.fetchOwnedRepos('community-test2'), isEmpty);
      expect(
        (await repository.fetchForkedRepos('community-test2')).map((CommunityRepo item) => item.id),
        <String>[forked.id],
      );
    });

    test('fork 自己的仓库会被拒绝', () async {
      final CommunityRepo origin = await repository.publishRepo(draft());

      await expectLater(
        repository.forkRepo(origin.id, newAuthorId: 'community-test1', newAuthorName: 'x'),
        throwsA(
          isA<CommunityException>().having(
            (CommunityException error) => error.failure,
            'failure',
            CommunityFailure.ownRepo,
          ),
        ),
      );
    });

    test('收藏可重复点但只算一次，取消后归零并出现在「我 star 的」里', () async {
      final CommunityRepo repo = await repository.publishRepo(draft());

      await repository.setStar(repo.id, userId: 'test', starred: true);
      await repository.setStar(repo.id, userId: 'test', starred: true);
      expect((await repository.fetchRepo(repo.id)).starCount, 1);

      final CommunityViewerState starred = await repository.fetchViewerState(
        repo.id,
        userId: 'test',
      );
      expect(starred.starred, isTrue);
      expect(
        (await repository.fetchStarredRepos('test')).map((CommunityRepo item) => item.id),
        <String>[repo.id],
      );

      await repository.setStar(repo.id, userId: 'test', starred: false);
      expect((await repository.fetchRepo(repo.id)).starCount, 0);
      expect(await repository.fetchStarredRepos('test'), isEmpty);
    });

    test('自己的仓库不能收藏', () async {
      final CommunityRepo repo = await repository.publishRepo(draft());

      await expectLater(
        repository.setStar(repo.id, userId: 'community-test1', starred: true),
        throwsA(
          isA<CommunityException>().having(
            (CommunityException error) => error.failure,
            'failure',
            CommunityFailure.ownRepo,
          ),
        ),
      );
    });

    test('下载记录 localDeckId，重复下载更新同一条记录', () async {
      final CommunityRepo repo = await repository.publishRepo(draft());

      await repository.recordDownload(repo.id, userId: 'test', localDeckId: 'local-deck-a');
      await repository.recordDownload(repo.id, userId: 'test', localDeckId: 'local-deck-b');

      expect((await repository.fetchRepo(repo.id)).downloadCount, 1);
      final CommunityViewerState state = await repository.fetchViewerState(repo.id, userId: 'test');
      expect(state.downloadedDeckId, 'local-deck-b');
      expect(state.starred, isFalse);
    });

    test('详情页拿不到的仓库会报 notFound', () async {
      await expectLater(
        repository.fetchRepo('repo-missing'),
        throwsA(
          isA<CommunityException>().having(
            (CommunityException error) => error.failure,
            'failure',
            CommunityFailure.notFound,
          ),
        ),
      );
    });
  });
}
