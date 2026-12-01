import 'dart:io';

import 'package:cardsharp/core/network/page.dart';
import 'package:cardsharp/core/storage/app_database.dart';
import 'package:cardsharp/features/decks/data/local_deck_repository.dart';
import 'package:cardsharp/features/decks/data/local_library_seed.dart';
import 'package:cardsharp/features/decks/domain/deck.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 预置数据只在「首次建库」写入：写多了会在重开时覆盖用户数据，写少了
/// 新账号第一次登录看到空书架。这里用临时文件真开一次库来验证边界。
void main() {
  late Directory dir;
  late File dbFile;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('cardsharp_seed_');
    dbFile = File('${dir.path}/cache_community-test1.db');
  });

  tearDown(() {
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  AppDatabase open({List<LocalSeedDeck> seed = const <LocalSeedDeck>[]}) =>
      AppDatabase(NativeDatabase(dbFile), seed: seed);

  test('首次建库写入预置卡片集与卡片', () async {
    final AppDatabase db = open(seed: localLibrarySeedFor('community-test1'));
    addTearDown(db.close);

    final PagedResult<Deck> page = await LocalDeckRepository(db).fetchDecks(limit: 20);

    expect(page.items, hasLength(1));
    expect(page.items.single.title, 'N2 核心词汇 · 环境篇');
    expect(page.items.single.cardCount, 3);
  });

  test('重开已有库不会重复写种子', () async {
    final AppDatabase first = open(seed: localLibrarySeedFor('community-test1'));
    // 先真查一次，确保库文件已建立、种子已落盘（惰性打开的库直接 close 可能什么都不做）。
    expect((await LocalDeckRepository(first).fetchDecks(limit: 20)).items, hasLength(1));
    await first.close();

    final AppDatabase second = open();
    addTearDown(second.close);

    final PagedResult<Deck> page = await LocalDeckRepository(second).fetchDecks(limit: 20);

    expect(page.items, hasLength(1), reason: '重开时 onCreate 不该再跑');
    expect(page.items.single.cardCount, 3);
  });

  test('不传种子时建的是空库（既有测试与真实空库行为不变）', () async {
    final AppDatabase db = open();
    addTearDown(db.close);

    final PagedResult<Deck> page = await LocalDeckRepository(db).fetchDecks(limit: 20);

    expect(page.items, isEmpty);
  });
}
