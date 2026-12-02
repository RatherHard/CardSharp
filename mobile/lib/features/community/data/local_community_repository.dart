import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/network/page.dart';
import '../../cards/domain/card.dart';
import '../domain/community_repo.dart';
import '../domain/community_repo_card.dart';
import '../domain/community_repo_draft.dart';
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

  /// 自增序号：同一毫秒内连续建仓时保证 id 不撞。
  static int _seq = 0;

  String _newId(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  @override
  Future<PagedResult<CommunityRepo>> fetchRepos({
    String? cursor,
    int limit = 20,
    String? viewerId,
  }) async {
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
      repos.add(await _toRepo(row, viewerId: viewerId));
    }
    return PagedResult<CommunityRepo>(
      items: List<CommunityRepo>.unmodifiable(repos),
      nextCursor: offset + rows.length < total ? '${offset + rows.length}' : null,
    );
  }

  @override
  Future<CommunityRepo> fetchRepo(String repoId, {String? viewerId}) async {
    final CommunityRepoRow row = await _requireRepo(repoId);
    return _toRepo(row, viewerId: viewerId);
  }

  @override
  Future<List<CommunityRepoCard>> fetchRepoCards(String repoId) async {
    final List<CommunityRepoCardRow> rows =
        await (_db.select(_db.communityRepoCards)
              ..where((CommunityRepoCards t) => t.repoId.equals(repoId))
              ..orderBy(<OrderingTerm Function(CommunityRepoCards)>[
                (CommunityRepoCards t) => OrderingTerm.asc(t.sortOrder),
              ]))
            .get();
    return <CommunityRepoCard>[
      for (final CommunityRepoCardRow row in rows)
        CommunityRepoCard(
          id: row.id,
          repoId: row.repoId,
          sortOrder: row.sortOrder,
          fields: CardFields.fromJson(jsonDecode(row.fields) as Map<String, dynamic>),
        ),
    ];
  }

  @override
  Future<List<CommunityRepo>> fetchOwnedRepos(String authorId, {String? viewerId}) async {
    return _fetchByAuthor(authorId, viewerId: viewerId, forksOnly: false);
  }

  @override
  Future<List<CommunityRepo>> fetchForkedRepos(String authorId, {String? viewerId}) async {
    return _fetchByAuthor(authorId, viewerId: viewerId, forksOnly: true);
  }

  Future<List<CommunityRepo>> _fetchByAuthor(
    String authorId, {
    String? viewerId,
    required bool forksOnly,
  }) async {
    final List<CommunityRepoRow> rows =
        await (_db.select(_db.communityRepos)
              ..where(
                (CommunityRepos t) =>
                    t.authorId.equals(authorId) &
                    t.deletedAt.isNull() &
                    (forksOnly ? t.forkedFromRepoId.isNotNull() : t.forkedFromRepoId.isNull()),
              )
              ..orderBy(<OrderingTerm Function(CommunityRepos)>[
                (CommunityRepos t) => OrderingTerm.desc(t.updatedAt),
              ]))
            .get();
    return <CommunityRepo>[
      for (final CommunityRepoRow row in rows) await _toRepo(row, viewerId: viewerId),
    ];
  }

  @override
  Future<List<CommunityRepo>> fetchStarredRepos(String userId) async {
    final JoinedSelectStatement<HasResultSet, dynamic> query = _db.select(_db.communityLinks).join(
      <Join<HasResultSet, dynamic>>[
        innerJoin(_db.communityRepos, _db.communityRepos.id.equalsExp(_db.communityLinks.repoId)),
      ],
    );
    query
      ..where(
        _db.communityLinks.userId.equals(userId) &
            _db.communityLinks.kind.equals('star') &
            _db.communityRepos.deletedAt.isNull(),
      )
      ..orderBy(<OrderingTerm>[OrderingTerm.desc(_db.communityLinks.createdAt)]);

    final List<TypedResult> rows = await query.get();
    final List<CommunityRepo> repos = <CommunityRepo>[];
    for (final TypedResult result in rows) {
      repos.add(await _toRepo(result.readTable(_db.communityRepos), viewerId: userId));
    }
    return repos;
  }

  @override
  Future<CommunityRepo?> findRepoBySourceDeckId(String sourceDeckId) async {
    final CommunityRepoRow? row =
        await (_db.select(_db.communityRepos)
              ..where(
                (CommunityRepos t) => t.sourceDeckId.equals(sourceDeckId) & t.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      return null;
    }
    return _toRepo(row, viewerId: row.authorId);
  }

  @override
  Future<CommunityViewerState> fetchViewerState(String repoId, {required String userId}) async {
    final bool starred = await _hasLink(repoId, userId, 'star');
    final CommunityLinkRow? download =
        await (_db.select(_db.communityLinks)
              ..where(
                (CommunityLinks t) =>
                    t.repoId.equals(repoId) & t.userId.equals(userId) & t.kind.equals('download'),
              )
              ..limit(1))
            .getSingleOrNull();
    return CommunityViewerState(starred: starred, downloadedDeckId: download?.localDeckId);
  }

  @override
  Future<CommunityRepo> publishRepo(CommunityRepoDraft draft) async {
    if (await findRepoBySourceDeckId(draft.sourceDeckId) != null) {
      throw const CommunityException(CommunityFailure.alreadyPublished);
    }
    final int now = DateTime.now().millisecondsSinceEpoch;
    final String repoId = _newId('repo');
    await _db.transaction(() async {
      await _db
          .into(_db.communityRepos)
          .insert(
            CommunityReposCompanion.insert(
              id: repoId,
              authorId: draft.authorId,
              authorName: draft.authorName,
              title: draft.title,
              description: draft.description,
              color: Value<String>(draft.color),
              cardType: Value<String>(draft.cardType),
              config: Value<String>(jsonEncode(draft.config)),
              cardCount: Value<int>(draft.cards.length),
              version: const Value<int>(1),
              sourceDeckId: Value<String>(draft.sourceDeckId),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _replaceCards(repoId, draft.cards);
    });
    return fetchRepo(repoId, viewerId: draft.authorId);
  }

  @override
  Future<CommunityRepo> pushRepo(
    String repoId, {
    required String authorId,
    required String title,
    required String description,
    required String color,
    required String cardType,
    required Map<String, dynamic> config,
    required List<CardFields> cards,
  }) async {
    final CommunityRepoRow row = await _requireRepo(repoId);
    if (row.authorId != authorId) {
      throw const CommunityException(CommunityFailure.notAuthor);
    }
    final int now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await (_db.update(
        _db.communityRepos,
      )..where((CommunityRepos t) => t.id.equals(repoId))).write(
        CommunityReposCompanion(
          title: Value<String>(title),
          description: Value<String>(description),
          color: Value<String>(color),
          cardType: Value<String>(cardType),
          config: Value<String>(jsonEncode(config)),
          cardCount: Value<int>(cards.length),
          version: Value<int>(row.version + 1),
          updatedAt: Value<int>(now),
        ),
      );
      await _replaceCards(repoId, cards);
    });
    return fetchRepo(repoId, viewerId: authorId);
  }

  @override
  Future<CommunityRepo> forkRepo(
    String repoId, {
    required String newAuthorId,
    required String newAuthorName,
  }) async {
    final CommunityRepoRow origin = await _requireRepo(repoId);
    if (origin.authorId == newAuthorId) {
      throw const CommunityException(CommunityFailure.ownRepo);
    }
    final String forkedId = _newId('repo');
    final List<CommunityRepoCardRow> originCards =
        await (_db.select(_db.communityRepoCards)
              ..where((CommunityRepoCards t) => t.repoId.equals(repoId))
              ..orderBy(<OrderingTerm Function(CommunityRepoCards)>[
                (CommunityRepoCards t) => OrderingTerm.asc(t.sortOrder),
              ]))
            .get();
    final int now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _db
          .into(_db.communityRepos)
          .insert(
            CommunityReposCompanion.insert(
              id: forkedId,
              authorId: newAuthorId,
              authorName: newAuthorName,
              title: origin.title,
              description: origin.description,
              color: Value<String>(origin.color),
              cardType: Value<String>(origin.cardType),
              config: Value<String>(origin.config),
              cardCount: Value<int>(origin.cardCount),
              version: const Value<int>(1),
              forkedFromRepoId: Value<String>(repoId),
              forkedFromVersion: Value<int>(origin.version),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db.batch((Batch batch) {
        batch.insertAll(_db.communityRepoCards, <CommunityRepoCardsCompanion>[
          for (int i = 0; i < originCards.length; i++)
            CommunityRepoCardsCompanion.insert(
              id: '$forkedId-card-$i',
              repoId: forkedId,
              sortOrder: i,
              fields: originCards[i].fields,
            ),
        ]);
      });
    });
    return fetchRepo(forkedId, viewerId: newAuthorId);
  }

  @override
  Future<void> bindSourceDeck(String repoId, String sourceDeckId) async {
    await (_db.update(_db.communityRepos)..where((CommunityRepos t) => t.id.equals(repoId))).write(
      CommunityReposCompanion(sourceDeckId: Value<String>(sourceDeckId)),
    );
  }

  @override
  Future<void> deleteRepo(String repoId) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.communityLinks,
      )..where((CommunityLinks t) => t.repoId.equals(repoId))).go();
      await (_db.delete(
        _db.communityRepoCards,
      )..where((CommunityRepoCards t) => t.repoId.equals(repoId))).go();
      await (_db.delete(_db.communityRepos)..where((CommunityRepos t) => t.id.equals(repoId))).go();
    });
  }

  @override
  Future<CommunityRepo> setStar(
    String repoId, {
    required String userId,
    required bool starred,
  }) async {
    final CommunityRepoRow row = await _requireRepo(repoId);
    if (row.authorId == userId) {
      throw const CommunityException(CommunityFailure.ownRepo);
    }
    if (starred) {
      final bool exists = await _hasLink(repoId, userId, 'star');
      if (!exists) {
        await _db
            .into(_db.communityLinks)
            .insert(
              CommunityLinksCompanion.insert(
                id: _newId('link'),
                repoId: repoId,
                userId: userId,
                kind: 'star',
                createdAt: DateTime.now().millisecondsSinceEpoch,
              ),
            );
      }
    } else {
      await (_db.delete(_db.communityLinks)..where(
            (CommunityLinks t) =>
                t.repoId.equals(repoId) & t.userId.equals(userId) & t.kind.equals('star'),
          ))
          .go();
    }
    return fetchRepo(repoId, viewerId: userId);
  }

  @override
  Future<void> recordDownload(
    String repoId, {
    required String userId,
    required String localDeckId,
  }) async {
    final CommunityRepoRow row = await _requireRepo(repoId);
    if (row.authorId == userId) {
      throw const CommunityException(CommunityFailure.ownRepo);
    }
    final CommunityLinkRow? existing =
        await (_db.select(_db.communityLinks)
              ..where(
                (CommunityLinks t) =>
                    t.repoId.equals(repoId) & t.userId.equals(userId) & t.kind.equals('download'),
              )
              ..limit(1))
            .getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.communityLinks)
          .insert(
            CommunityLinksCompanion.insert(
              id: _newId('link'),
              repoId: repoId,
              userId: userId,
              kind: 'download',
              localDeckId: Value<String>(localDeckId),
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );
      return;
    }
    // 重复下载：同一份卡片集可能被覆盖过（id 不变），也可能换了新集，更新指过去即可。
    if (existing.localDeckId != localDeckId) {
      await (_db.update(_db.communityLinks)..where((CommunityLinks t) => t.id.equals(existing.id)))
          .write(CommunityLinksCompanion(localDeckId: Value<String>(localDeckId)));
    }
  }

  Future<CommunityRepoRow> _requireRepo(String repoId) async {
    final CommunityRepoRow? row =
        await (_db.select(_db.communityRepos)
              ..where((CommunityRepos t) => t.id.equals(repoId) & t.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      throw const CommunityException(CommunityFailure.notFound);
    }
    return row;
  }

  Future<void> _replaceCards(String repoId, List<CardFields> cards) async {
    await (_db.delete(
      _db.communityRepoCards,
    )..where((CommunityRepoCards t) => t.repoId.equals(repoId))).go();
    if (cards.isEmpty) {
      return;
    }
    await _db.batch((Batch batch) {
      batch.insertAll(_db.communityRepoCards, <CommunityRepoCardsCompanion>[
        for (int i = 0; i < cards.length; i++)
          CommunityRepoCardsCompanion.insert(
            id: '$repoId-card-$i',
            repoId: repoId,
            sortOrder: i,
            fields: jsonEncode(cards[i].toJson()),
          ),
      ]);
    });
  }

  Future<bool> _hasLink(String repoId, String userId, String kind) async {
    final CommunityLinkRow? row =
        await (_db.select(_db.communityLinks)
              ..where(
                (CommunityLinks t) =>
                    t.repoId.equals(repoId) & t.userId.equals(userId) & t.kind.equals(kind),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  Future<CommunityRepo> _toRepo(CommunityRepoRow row, {String? viewerId}) async {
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
      sourceDeckId: row.sourceDeckId,
      forkedFromRepoId: row.forkedFromRepoId,
      forkedFromVersion: row.forkedFromVersion,
      starCount: await _countLinks(row.id, 'star'),
      downloadCount: await _countLinks(row.id, 'download'),
      forkCount: await _countForks(row.id),
      starredByMe: viewerId != null && await _hasLink(row.id, viewerId, 'star'),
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
