import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// 卡片集缓存（服务端 `decks` 的本地副本）。
///
/// 列名与后端保持一致（snake_case），`config` / `stats` 以 JSON 原文存放，
/// 客户端不解析其内部结构——这样接后端时不需要写字段映射。
class LocalDecks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get color => text().withDefault(const Constant(''))();
  TextColumn get cardType => text().withDefault(const Constant('memory'))();
  TextColumn get folderId => text().nullable()();
  TextColumn get config => text().withDefault(const Constant('{}'))();
  TextColumn get stats => text().withDefault(const Constant('{}'))();

  /// 本地新建时间（毫秒），用于保持列表顺序；接后端后改用服务端 `created_at`。
  IntColumn get createdAt => integer()();

  /// 用户拖动排序的结果（越小越靠前）。
  ///
  /// 默认 0：老数据全是 0，排序时按 `createdAt` 兜底，所以没拖动过的人看到的顺序不变。
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  IntColumn get updatedAt => integer()();

  /// 软删除（`docs/02` FR-2.5 回收站）；非空表示已删除。
  IntColumn get deletedAt => integer().nullable()();

  /// 权威编号（服务端将来下发，如内置示例的 `example.naiwa-family`）。
  ///
  /// 服务的「身份」字段：拉取云端权威版时按它判断「本地这条是不是同一个卡片集」，
  /// 编号相同就整条覆盖。null 表示用户手工新建、还没有资格身份。
  TextColumn get sourceKey => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// 卡片缓存（服务端 `cards` 的本地副本）。
class LocalCards extends Table {
  TextColumn get id => text()();
  TextColumn get deckId => text()();
  TextColumn get cardType => text().withDefault(const Constant('memory'))();

  /// `cards.fields` 的 JSON 原文（含 plaintext / ciphertext / hint / extra / question）。
  TextColumn get fields => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  /// 这张卡片是「跟着哪次删除卡片集一起进来的」：存卡片集 id。
  ///
  /// 为 null 表示用户单独删掉了这张卡片（回收站顶层按「卡片」列出、并标注来源）；
  /// 非 null 表示它跟着那个卡片集进了回收站（只在回收站里的卡片集详情里出现）。
  /// 两者分开，才能做到「恢复整个卡片集只带回它带走的卡片」。
  TextColumn get deletedWithDeck => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// 建库时写入的预置卡片集。
///
/// 只给演示账号用（数据见 `features/decks/data/local_library_seed.dart`）：
/// 普通测试库传空列表，保持「空库 = 空状态」的既有行为。
class LocalSeedDeck {
  const LocalSeedDeck({
    required this.id,
    required this.title,
    this.description = '',
    this.color = '',
    this.cards = const <String>[],
  });

  final String id;
  final String title;
  final String description;
  final String color;

  /// 每张卡片的 `fields` JSON 原文（与 `cards.fields` 列同形状）。
  final List<String> cards;
}

/// 文件夹（卡片集的上层组织方式，单层无嵌套，`docs/02` FR-2.1）。
///
/// 只存名字与排序：图标颜色由前端随机纯色绘制（`decisions-folders.md` F5）。
class LocalFolders extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  /// 删除文件夹时，原本属于它的卡片集 id（JSON 数组）。
  ///
  /// 删除时这些卡片集的 `folder_id` 会置空（回到首页），恢复文件夹时再按这份清单
  /// 还回去——这样「删除内容移回首页」与「恢复时一起回来」两条要求能同时成立。
  TextColumn get trashedDeckIds => text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// 本地缓存数据库。
///
/// 只存「服务端数据的副本」，不存排程结果、不计算 `due_at`（ADR-004 / ADR-006）。
@DriftDatabase(tables: <Type>[LocalDecks, LocalCards, LocalFolders])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e, {this.seed = const <LocalSeedDeck>[]});

  /// 只在新库创建那一刻写入的预置数据；空列表表示不预置。
  final List<LocalSeedDeck> seed;

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _insertSeedDecks();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // v1 → v2：卡片增加「跟着哪个卡片集一起进回收站」的标记。
      // 老库里的卡片都是 v1 之前就存在的，没有回收站历史，补空列即可。
      if (from < 2) {
        await m.addColumn(localCards, localCards.deletedWithDeck);
      }
      // v2 → v3：卡片集增加权威编号。老卡片集都是用户自己建的，没有编号，补空列即可。
      if (from < 3) {
        await m.addColumn(localDecks, localDecks.sourceKey);
      }
      // v3 → v4：新增文件夹表。老库没有文件夹，建空表即可，卡片集保持未分类。
      if (from < 4) {
        await m.createTable(localFolders);
      }
      // v4 → v5：卡片集增加拖动排序号。老数据补 0，排序再按创建时间兜底，顺序不变。
      if (from < 5) {
        await m.addColumn(localDecks, localDecks.sortOrder);
      }
    },
  );

  /// 建库时写入预置卡片集与卡片。
  ///
  /// 只在 `onCreate` 里调用一次：已有库不会重复写，也不会覆盖用户数据。
  Future<void> _insertSeedDecks() async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    for (int index = 0; index < seed.length; index++) {
      final LocalSeedDeck deck = seed[index];
      await into(localDecks).insert(
        LocalDecksCompanion.insert(
          id: deck.id,
          title: deck.title,
          description: Value<String>(deck.description),
          color: Value<String>(deck.color),
          createdAt: now + index,
          updatedAt: now + index,
        ),
      );
      for (int cardIndex = 0; cardIndex < deck.cards.length; cardIndex++) {
        await into(localCards).insert(
          LocalCardsCompanion.insert(
            id: '${deck.id}-card-$cardIndex',
            deckId: deck.id,
            fields: deck.cards[cardIndex],
            sortOrder: Value<int>(cardIndex),
            createdAt: now + index,
            updatedAt: now + index,
          ),
        );
      }
    }
  }
}
