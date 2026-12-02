import 'package:cardsharp/core/network/page.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/domain/community_repo_card.dart';
import 'package:cardsharp/features/community/domain/community_repo_draft.dart';
import 'package:cardsharp/features/community/domain/community_repository.dart';

/// 内存版社区仓储：行为与 `LocalCommunityRepository` 对齐，供页面/用例测试替身。
///
/// 只实现测试用得到的语义（计数、star、下载、fork、发布/推送），不做分页之外的
/// 排序兜底；`shouldFail` 用来验证错误态与重试。
class FakeCommunityRepository implements CommunityRepository {
  FakeCommunityRepository({List<CommunityRepo>? repos, Map<String, List<CardFields>>? cards})
    : _repos = <CommunityRepo>[...?repos],
      _cards = <String, List<CardFields>>{
        for (final MapEntry<String, List<CardFields>> entry
            in (cards ?? <String, List<CardFields>>{}).entries)
          entry.key: <CardFields>[...entry.value],
      };

  final List<CommunityRepo> _repos;
  final Map<String, List<CardFields>> _cards;

  /// repoId → 收藏该仓库的用户 id 集合。
  final Map<String, Set<String>> _stars = <String, Set<String>>{};

  /// repoId → userId → 下载落地的本地卡片集 id。
  final Map<String, Map<String, String>> _downloads = <String, Map<String, String>>{};

  /// 置 true 后下一次查询抛错，用来验证错误态与重试。
  bool shouldFail = false;

  /// fetchRepos 被调用次数（重试测试用）。
  int fetchCalls = 0;

  int _seq = 0;

  List<CommunityRepo> get repos => List<CommunityRepo>.unmodifiable(_repos);

  @override
  Future<PagedResult<CommunityRepo>> fetchRepos({
    String? cursor,
    int limit = 20,
    String? viewerId,
  }) async {
    fetchCalls++;
    if (shouldFail) throw StateError('社区共享库打开失败');
    final List<CommunityRepo> sorted = <CommunityRepo>[..._repos]
      ..sort((CommunityRepo a, CommunityRepo b) => b.updatedAt.compareTo(a.updatedAt));
    final int from = int.tryParse(cursor ?? '') ?? 0;
    final int to = (from + limit).clamp(0, sorted.length);
    return PagedResult<CommunityRepo>(
      items: <CommunityRepo>[
        for (final CommunityRepo repo in sorted.sublist(from, to))
          _compose(repo, viewerId: viewerId),
      ],
      nextCursor: to < sorted.length ? '$to' : null,
    );
  }

  @override
  Future<CommunityRepo> fetchRepo(String repoId, {String? viewerId}) async {
    return _compose(_require(repoId), viewerId: viewerId);
  }

  @override
  Future<List<CommunityRepoCard>> fetchRepoCards(String repoId) async {
    final List<CardFields> cards = _cards[repoId] ?? const <CardFields>[];
    return <CommunityRepoCard>[
      for (int index = 0; index < cards.length; index++)
        CommunityRepoCard(
          id: '$repoId-card-$index',
          repoId: repoId,
          sortOrder: index,
          fields: cards[index],
        ),
    ];
  }

  @override
  Future<List<CommunityRepo>> fetchOwnedRepos(String authorId, {String? viewerId}) async {
    return <CommunityRepo>[
      for (final CommunityRepo repo in _repos)
        if (repo.authorId == authorId && repo.forkedFromRepoId == null)
          _compose(repo, viewerId: viewerId),
    ];
  }

  @override
  Future<List<CommunityRepo>> fetchForkedRepos(String authorId, {String? viewerId}) async {
    return <CommunityRepo>[
      for (final CommunityRepo repo in _repos)
        if (repo.authorId == authorId && repo.forkedFromRepoId != null)
          _compose(repo, viewerId: viewerId),
    ];
  }

  @override
  Future<List<CommunityRepo>> fetchStarredRepos(String userId) async {
    return <CommunityRepo>[
      for (final CommunityRepo repo in _repos)
        if (_stars[repo.id]?.contains(userId) ?? false) _compose(repo, viewerId: userId),
    ];
  }

  @override
  Future<CommunityRepo?> findRepoBySourceDeckId(String sourceDeckId) async {
    for (final CommunityRepo repo in _repos) {
      if (repo.sourceDeckId == sourceDeckId) return _compose(repo);
    }
    return null;
  }

  @override
  Future<CommunityViewerState> fetchViewerState(String repoId, {required String userId}) async {
    _require(repoId);
    return CommunityViewerState(
      starred: _stars[repoId]?.contains(userId) ?? false,
      downloadedDeckId: _downloads[repoId]?[userId],
    );
  }

  @override
  Future<CommunityRepo> publishRepo(CommunityRepoDraft draft) async {
    for (final CommunityRepo repo in _repos) {
      if (repo.sourceDeckId == draft.sourceDeckId) {
        throw const CommunityException(CommunityFailure.alreadyPublished);
      }
    }
    final DateTime now = DateTime(2026, 12, 2);
    final CommunityRepo repo = CommunityRepo(
      id: 'repo-${_seq++}',
      authorId: draft.authorId,
      authorName: draft.authorName,
      title: draft.title,
      description: draft.description,
      color: draft.color,
      cardCount: draft.cards.length,
      version: 1,
      createdAt: now,
      updatedAt: now,
      sourceDeckId: draft.sourceDeckId,
    );
    _repos.add(repo);
    _cards[repo.id] = <CardFields>[...draft.cards];
    return _compose(repo);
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
    final CommunityRepo repo = _require(repoId);
    if (repo.authorId != authorId) throw const CommunityException(CommunityFailure.notAuthor);
    final CommunityRepo updated = CommunityRepo(
      id: repo.id,
      authorId: repo.authorId,
      authorName: repo.authorName,
      title: title,
      description: description,
      color: color,
      cardCount: cards.length,
      version: repo.version + 1,
      createdAt: repo.createdAt,
      updatedAt: repo.updatedAt.add(const Duration(minutes: 1)),
      sourceDeckId: repo.sourceDeckId,
      forkedFromRepoId: repo.forkedFromRepoId,
      forkedFromVersion: repo.forkedFromVersion,
    );
    _replace(updated);
    _cards[repoId] = <CardFields>[...cards];
    return _compose(updated);
  }

  @override
  Future<CommunityRepo> forkRepo(
    String repoId, {
    required String newAuthorId,
    required String newAuthorName,
  }) async {
    final CommunityRepo origin = _require(repoId);
    if (origin.authorId == newAuthorId) throw const CommunityException(CommunityFailure.ownRepo);
    final CommunityRepo forked = CommunityRepo(
      id: 'repo-fork-${_seq++}',
      authorId: newAuthorId,
      authorName: newAuthorName,
      title: origin.title,
      description: origin.description,
      color: origin.color,
      cardCount: origin.cardCount,
      version: 1,
      createdAt: origin.createdAt,
      updatedAt: origin.updatedAt,
      forkedFromRepoId: origin.id,
      forkedFromVersion: origin.version,
    );
    _repos.add(forked);
    _cards[forked.id] = <CardFields>[...?_cards[repoId]];
    return _compose(forked);
  }

  @override
  Future<void> bindSourceDeck(String repoId, String sourceDeckId) async {
    final CommunityRepo repo = _require(repoId);
    _replace(_copy(repo, sourceDeckId: sourceDeckId));
  }

  @override
  Future<void> deleteRepo(String repoId) async {
    _repos.removeWhere((CommunityRepo repo) => repo.id == repoId);
    _cards.remove(repoId);
    _stars.remove(repoId);
    _downloads.remove(repoId);
  }

  @override
  Future<CommunityRepo> setStar(
    String repoId, {
    required String userId,
    required bool starred,
  }) async {
    final CommunityRepo repo = _require(repoId);
    if (repo.authorId == userId) throw const CommunityException(CommunityFailure.ownRepo);
    final Set<String> users = _stars.putIfAbsent(repoId, () => <String>{});
    if (starred) {
      users.add(userId);
    } else {
      users.remove(userId);
    }
    return _compose(repo, viewerId: userId);
  }

  @override
  Future<void> recordDownload(
    String repoId, {
    required String userId,
    required String localDeckId,
  }) async {
    final CommunityRepo repo = _require(repoId);
    if (repo.authorId == userId) throw const CommunityException(CommunityFailure.ownRepo);
    _downloads.putIfAbsent(repoId, () => <String, String>{})[userId] = localDeckId;
  }

  CommunityRepo _require(String repoId) {
    for (final CommunityRepo repo in _repos) {
      if (repo.id == repoId) return repo;
    }
    throw const CommunityException(CommunityFailure.notFound);
  }

  void _replace(CommunityRepo repo) {
    final int index = _repos.indexWhere((CommunityRepo item) => item.id == repo.id);
    if (index >= 0) _repos[index] = repo;
  }

  /// 查询时现算计数与「我是否 star」，与本地仓储同一口径。
  CommunityRepo _compose(CommunityRepo repo, {String? viewerId}) => _copy(
    repo,
    starCount: _stars[repo.id]?.length ?? 0,
    downloadCount: _downloads[repo.id]?.length ?? 0,
    forkCount: _repos.where((CommunityRepo item) => item.forkedFromRepoId == repo.id).length,
    starredByMe: viewerId != null && (_stars[repo.id]?.contains(viewerId) ?? false),
  );

  CommunityRepo _copy(
    CommunityRepo repo, {
    String? sourceDeckId,
    int? starCount,
    int? downloadCount,
    int? forkCount,
    bool? starredByMe,
  }) => CommunityRepo(
    id: repo.id,
    authorId: repo.authorId,
    authorName: repo.authorName,
    title: repo.title,
    description: repo.description,
    color: repo.color,
    cardCount: repo.cardCount,
    version: repo.version,
    createdAt: repo.createdAt,
    updatedAt: repo.updatedAt,
    sourceDeckId: sourceDeckId ?? repo.sourceDeckId,
    forkedFromRepoId: repo.forkedFromRepoId,
    forkedFromVersion: repo.forkedFromVersion,
    starCount: starCount ?? repo.starCount,
    downloadCount: downloadCount ?? repo.downloadCount,
    forkCount: forkCount ?? repo.forkCount,
    starredByMe: starredByMe ?? repo.starredByMe,
  );
}
