import 'dart:io';

import 'package:cardsharp/core/storage/app_database.dart';
import 'package:cardsharp/features/decks/data/local_deck_repository.dart';
import 'package:cardsharp/features/decks/domain/deck.dart';
import 'package:cardsharp/features/folders/data/local_folder_repository.dart';
import 'package:cardsharp/features/folders/domain/folder_repository.dart';
// 断言用的 isNull / isNotNull 来自 flutter_test，这里把 drift 的同名辅助函数挡住。
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 文件夹的本地实现测试：重点是把「删除时卡片集移回首页、恢复时一起回来」
/// （`decisions-folders.md` F12/F13）真的跑一遍。
void main() {
  late Directory dir;
  late File dbFile;
  late AppDatabase db;
  late LocalFolderRepository folders;
  late LocalDeckRepository decks;

  AppDatabase open() => AppDatabase(NativeDatabase(dbFile));

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('cardsharp_folder_db_');
    dbFile = File('${dir.path}/folder_test.db');
    db = open();
    folders = LocalFolderRepository(db);
    decks = LocalDeckRepository(db);
  });

  tearDown(() async {
    await db.close();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  /// 建一张卡片集并（可选）直接把它挂到某个文件夹下。
  ///
  /// 仓储端口目前没有「移动到文件夹」的方法（P2 才做），所以测试里直接改库列。
  Future<String> deckIn(String title, {String? folderId}) async {
    final Deck deck = await decks.createDeck(title: title);
    if (folderId != null) {
      await (db.update(db.localDecks)..where((LocalDecks t) => t.id.equals(deck.id))).write(
        LocalDecksCompanion(folderId: Value<String?>(folderId)),
      );
    }
    return deck.id;
  }

  Future<Deck?> readDeck(String id) async {
    final List<Deck> all = (await decks.fetchDecks(limit: 100)).items;
    for (final Deck deck in all) {
      if (deck.id == id) {
        return deck;
      }
    }
    return null;
  }

  test('新建文件夹：名字去空格，按创建顺序读回', () async {
    await folders.createFolder('  考研政治 ');
    await folders.createFolder('英语');

    final List<FolderSummary> list = await folders.fetchFolders();
    expect(list.map((FolderSummary f) => f.name), <String>['考研政治', '英语']);
    expect(list.map((FolderSummary f) => f.sortOrder), <int>[0, 1]);
  });

  test('删除文件夹：卡片集移回首页，且恢复时能一起回来', () async {
    final FolderSummary folder = await folders.createFolder('考研政治');
    final String inside1 = await deckIn('马原', folderId: folder.id);
    final String inside2 = await deckIn('毛中特', folderId: folder.id);
    final String outside = await deckIn('首页的');

    await folders.trashFolder(folder.id);

    // 文件夹从首页消失，卡片集还在、只是回到未分类（F12）。
    expect(await folders.fetchFolders(), isEmpty);
    expect((await readDeck(inside1))?.folderId, isNull);
    expect((await readDeck(inside2))?.folderId, isNull);
    expect((await readDeck(outside))?.folderId, isNull);

    // 恢复：归还归属（F13），并把记下的清单清空。
    final List<String> restored = await folders.restoreFolder(folder.id);
    expect(restored, <String>[inside1, inside2]);
    expect((await readDeck(inside1))?.folderId, folder.id);
    expect((await readDeck(inside2))?.folderId, folder.id);
    expect((await readDeck(outside))?.folderId, isNull);
    expect((await folders.fetchFolders()).single.trashedDeckIds, isEmpty);
  });

  test('彻底删除文件夹：卡片集保持未分类，数据不丢', () async {
    final FolderSummary folder = await folders.createFolder('临时');
    final String inside = await deckIn('卡片集', folderId: folder.id);

    await folders.trashFolder(folder.id);
    await folders.purgeFolder(folder.id);

    expect(await folders.fetchFolders(), isEmpty);
    expect(await readDeck(inside), isNotNull);
    expect((await readDeck(inside))?.folderId, isNull);
    // 彻底删除后恢复已经没有对象可言。
    expect(await folders.restoreFolder(folder.id), isEmpty);
  });

  test('关掉数据库再打开，文件夹还在', () async {
    await folders.createFolder('持久化');
    await db.close();

    db = open();
    folders = LocalFolderRepository(db);
    final List<FolderSummary> list = await folders.fetchFolders();
    expect(list.single.name, '持久化');
  });

  test('拖动后保存文件夹顺序：重开库仍是新顺序', () async {
    final FolderSummary a = await folders.createFolder('甲');
    final FolderSummary b = await folders.createFolder('乙');

    await folders.saveFolderOrder(<String>[b.id, a.id]);
    expect((await folders.fetchFolders()).map((FolderSummary f) => f.name), <String>['乙', '甲']);

    await db.close();
    db = open();
    folders = LocalFolderRepository(db);
    expect((await folders.fetchFolders()).map((FolderSummary f) => f.name), <String>['乙', '甲']);
  });

  test('删除文件夹：超过一页（25 条）的卡片集也全部移回首页', () async {
    final FolderSummary folder = await folders.createFolder('大文件夹');
    for (int i = 0; i < 25; i++) {
      await deckIn('集$i', folderId: folder.id);
    }

    await folders.trashFolder(folder.id);

    // 25 张全部回到首页（列表一页只有 20 条，这里必须靠仓储自己查全）。
    final List<Deck> home = (await decks.fetchDecks(limit: 100)).items;
    expect(home, hasLength(25));
    expect(home.where((Deck deck) => deck.folderId != null), isEmpty);

    // 恢复文件夹：25 张一起回来。
    final List<String> restored = await folders.restoreFolder(folder.id);
    expect(restored, hasLength(25));
    final List<Deck> back = (await decks.fetchDecks(limit: 100)).items;
    expect(back.every((Deck deck) => deck.folderId == folder.id), isTrue);
  });

  test('回收站能查到删除的文件夹，恢复后消失', () async {
    final FolderSummary folder = await folders.createFolder('考研政治');
    await folders.trashFolder(folder.id);

    expect((await folders.fetchTrashedFolders()).single.folder.name, '考研政治');
    expect(await folders.fetchFolders(), isEmpty);

    await folders.restoreFolder(folder.id);
    expect(await folders.fetchTrashedFolders(), isEmpty);
    expect((await folders.fetchFolders()).single.name, '考研政治');
  });
}
