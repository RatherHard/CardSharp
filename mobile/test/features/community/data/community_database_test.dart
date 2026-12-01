import 'dart:io';

import 'package:cardsharp/features/community/data/community_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 社区共享库的建库边界：预置仓库只在首次建库写一次，重开不能重复；
/// 测试（以及未来没有预置需求的场景）要能用空库验证查询。
void main() {
  late Directory dir;
  late File dbFile;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('cardsharp_community_');
    dbFile = File('${dir.path}/community_mock.db');
  });

  tearDown(() {
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  CommunityDatabase open({bool withPlaceholderRepos = true}) =>
      CommunityDatabase(NativeDatabase(dbFile), withPlaceholderRepos: withPlaceholderRepos);

  test('首次建库写入两条占位仓库，作者是社区测试账号', () async {
    final CommunityDatabase db = open();
    addTearDown(db.close);

    final List<CommunityRepoRow> rows = await db.select(db.communityRepos).get();

    expect(rows, hasLength(2));
    expect(rows.map((CommunityRepoRow row) => row.authorId).toSet(), <String>{
      'community-test1',
      'community-test2',
    });
    expect(
      rows.map((CommunityRepoRow row) => row.title),
      containsAll(<String>['N2 核心词汇 · 环境篇', 'N2 核心词汇 · 职场篇']),
    );
    // 占位仓库是空仓：卡数 0，等作者登录后从本地卡片集「推送」才有内容。
    expect(rows.every((CommunityRepoRow row) => row.cardCount == 0), isTrue);
    expect(rows.every((CommunityRepoRow row) => row.deletedAt == null), isTrue);
  });

  test('关掉预置时建的是空库', () async {
    final CommunityDatabase db = open(withPlaceholderRepos: false);
    addTearDown(db.close);

    expect(await db.select(db.communityRepos).get(), isEmpty);
  });

  test('重开已有库不会重复写占位仓库', () async {
    final CommunityDatabase first = open();
    // 先真查一次，确保库文件已建立、种子已落盘。
    expect(await first.select(first.communityRepos).get(), hasLength(2));
    await first.close();

    final CommunityDatabase second = open();
    addTearDown(second.close);

    expect(
      await second.select(second.communityRepos).get(),
      hasLength(2),
      reason: '重开时 onCreate 不该再跑',
    );
  });
}
