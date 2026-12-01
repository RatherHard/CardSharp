import 'package:cardsharp/features/auth/domain/development_account.dart';
import 'package:flutter_test/flutter_test.dart';

/// 内置账号清单：登录页展示、假登录校验、分库键三处都依赖它，改坏一处就会
/// 出现「登录页列出的账号登不进去」这类不一致，所以单独守一道。
void main() {
  test('内置三个账号，密码统一，主账号是 test', () {
    expect(DevelopmentAccount.all, hasLength(3));
    expect(DevelopmentAccount.all.map((DevelopmentAccount account) => account.username), <String>[
      'test',
      'community-test1',
      'community-test2',
    ]);
    expect(DevelopmentAccount.primary.username, 'test');
    for (final DevelopmentAccount account in DevelopmentAccount.all) {
      expect(account.password, DevelopmentAccount.defaultPassword);
    }
  });

  test('findByUsername 能命中每个内置账号', () {
    for (final DevelopmentAccount account in DevelopmentAccount.all) {
      final DevelopmentAccount? found = DevelopmentAccount.findByUsername(account.username);
      expect(found?.username, account.username);
      expect(found?.password, account.password);
    }
  });

  test('findByUsername 不认未知账号，且大小写敏感', () {
    expect(DevelopmentAccount.findByUsername('admin'), isNull);
    expect(DevelopmentAccount.findByUsername('Test'), isNull);
    expect(DevelopmentAccount.findByUsername('community-test3'), isNull);
    expect(DevelopmentAccount.findByUsername(''), isNull);
  });
}
