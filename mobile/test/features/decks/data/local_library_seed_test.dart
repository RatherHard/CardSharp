import 'dart:convert';

import 'package:cardsharp/core/storage/app_database.dart';
import 'package:cardsharp/features/auth/domain/development_account.dart';
import 'package:cardsharp/features/decks/data/local_library_seed.dart';
import 'package:flutter_test/flutter_test.dart';

/// 预置数据是「三个账号第一次登录就能看到东西」的唯一来源。
void main() {
  test('三个内置账号各有一份预置卡片集，标题互不相同', () {
    final List<String> titles = <String>[];
    for (final DevelopmentAccount account in DevelopmentAccount.all) {
      final List<LocalSeedDeck> seed = localLibrarySeedFor(account.username);
      expect(seed, hasLength(1), reason: '${account.username} 应该预置一个卡片集');
      expect(seed.single.cards, hasLength(3));
      expect(seed.single.id, isNotEmpty);
      expect(seed.single.title, isNotEmpty);
      titles.add(seed.single.title);
    }
    expect(titles.toSet(), hasLength(titles.length), reason: '三个账号的预置集标题不该重名');
  });

  test('非内置账号不写预置数据', () {
    expect(localLibrarySeedFor('admin'), isEmpty);
    expect(localLibrarySeedFor(''), isEmpty);
  });

  test('预置卡片的字段是合法 JSON，题面与答案都非空', () {
    for (final DevelopmentAccount account in DevelopmentAccount.all) {
      for (final String raw in localLibrarySeedFor(account.username).single.cards) {
        final Map<String, dynamic> fields = jsonDecode(raw) as Map<String, dynamic>;
        expect(fields['plaintext'], isNotEmpty);
        expect(fields['ciphertext'], isNotEmpty);
        expect(fields['question'], isNotEmpty);
      }
    }
  });
}
