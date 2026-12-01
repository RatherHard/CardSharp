import 'package:drift/drift.dart';

part 'community_database.g.dart';

/// 社区广场的仓库（快照）。
///
/// 共享库是**跨账号**的（决策 D15）：三个内置账号读同一份 `community_mock.db`，
/// 才能演示「别人看到我发布的仓库」。字段口径见
/// `docs/decisions-community.md` §三，与后端 `community_repos` 表一一对应。
@DataClassName('CommunityRepoRow')
@TableIndex(name: 'idx_community_repos_deleted_created', columns: {#deletedAt, #createdAt})
@TableIndex(name: 'idx_community_repos_author', columns: {#authorId, #deletedAt})
class CommunityRepos extends Table {
  TextColumn get id => text()();
  TextColumn get authorId => text()();
  TextColumn get authorName => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get color => text().withDefault(const Constant<String>(''))();

  /// 封面图在共享目录里的相对路径；本轮没有封面图，先留列。
  TextColumn get coverPath => text().nullable()();
  TextColumn get cardType => text().withDefault(const Constant<String>('memory'))();
  TextColumn get config => text().withDefault(const Constant<String>('{}'))();
  IntColumn get cardCount => integer().withDefault(const Constant<int>(0))();
  TextColumn get contentHash => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant<int>(1))();
  TextColumn get forkedFromRepoId => text().nullable()();
  IntColumn get forkedFromVersion => integer().nullable()();

  /// 作者本地卡片集 id：只有作者自己的库认这个值，用来判断「是否有未推送改动」。
  TextColumn get sourceDeckId => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// 仓库里的卡片快照：`fields` 原样存 `CardFields` JSON，导入时零转换。
@DataClassName('CommunityRepoCardRow')
@TableIndex(name: 'idx_community_repo_cards_repo', columns: {#repoId, #sortOrder})
class CommunityRepoCards extends Table {
  TextColumn get id => text()();
  TextColumn get repoId => text()();
  IntColumn get sortOrder => integer()();
  TextColumn get fields => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// 收藏（star）/ 下载关系。唯一约束保证同一用户对同一仓库只能 star 一次。
@DataClassName('CommunityLinkRow')
@TableIndex(
  name: 'idx_community_links_repo_user_kind',
  columns: {#repoId, #userId, #kind},
  unique: true,
)
class CommunityLinks extends Table {
  TextColumn get id => text()();
  TextColumn get repoId => text()();
  TextColumn get userId => text()();
  TextColumn get kind => text()();
  TextColumn get localDeckId => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// 社区共享库（`community_mock.db`）。
///
/// 只在组合根创建一次（`main.dart` 的 `communityDatabaseProvider`），不随登录账号
/// 开关——这正是「别人能看到我上传的仓库」能成立的前提。
@DriftDatabase(tables: <Type>[CommunityRepos, CommunityRepoCards, CommunityLinks])
class CommunityDatabase extends _$CommunityDatabase {
  CommunityDatabase(super.e, {this.withPlaceholderRepos = true});

  /// 首次建库是否写入两条占位仓库（决策 D14 的社区部分）。
  ///
  /// 测试里关掉它可以用空库验证查询与计数。
  final bool withPlaceholderRepos;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      if (withPlaceholderRepos) {
        await _insertPlaceholderRepos();
      }
    },
  );

  /// 预置两条空仓库，作者分别是两个社区测试账号。
  ///
  /// 为什么预置：新装的设备上广场不能是空的，否则「点进去什么都没有」会让人以为
  /// 功能没做；`source_deck_id` 指向各账号的预置卡片集，登录后「推送」即可把
  /// 内容填进同一个仓库。
  Future<void> _insertPlaceholderRepos() async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await batch((Batch batch) {
      batch.insertAll(communityRepos, <CommunityReposCompanion>[
        CommunityReposCompanion.insert(
          id: 'repo-community-test1-n2-environment',
          authorId: 'community-test1',
          authorName: 'community-test1',
          title: 'N2 核心词汇 · 环境篇',
          description: '日语项目备考用：环境话题的常见词汇。',
          color: const Value<String>('#10B981'),
          sourceDeckId: const Value<String>('seed-community-test1-n2-environment'),
          cardCount: const Value<int>(0),
          createdAt: now,
          updatedAt: now,
        ),
        CommunityReposCompanion.insert(
          id: 'repo-community-test2-n2-workplace',
          authorId: 'community-test2',
          authorName: 'community-test2',
          title: 'N2 核心词汇 · 职场篇',
          description: '日语项目备考用：求职与职场场景的常见词汇。',
          color: const Value<String>('#F59E0B'),
          sourceDeckId: const Value<String>('seed-community-test2-n2-workplace'),
          cardCount: const Value<int>(0),
          createdAt: now + 1,
          updatedAt: now + 1,
        ),
      ]);
    });
  }
}
