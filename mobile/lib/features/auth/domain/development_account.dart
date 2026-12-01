/// 本期假登录使用的内置账号。
///
/// 放在 domain 而不是 data：登录页需要把它展示给使用者，而 presentation 只允许
/// 依赖 domain / application，不能反向依赖 data 实现（否则接后端换实现时页面要跟着改）。
///
/// 为什么要三个账号：社区功能要演示「A 发布、B 在广场看到」，同一台机器必须能
/// 以不同身份登录；三个账号权限完全对等，各自有独立的本地库（`cache_<用户>.db`）。
class DevelopmentAccount {
  const DevelopmentAccount({required this.username, required this.password});

  final String username;
  final String password;

  /// 内置账号清单。密码统一为 [defaultPassword]：本期是本地假登录，不承担真实安全职责。
  static const String defaultPassword = '123456';

  /// 主账号（历史上唯一的测试账号 `test`）。测试与文档里说「测试账号」时指它。
  static const DevelopmentAccount primary = DevelopmentAccount(
    username: 'test',
    password: defaultPassword,
  );

  /// 主账号 + 两个社区演示账号。顺序即登录页展示顺序。
  static const List<DevelopmentAccount> all = <DevelopmentAccount>[
    primary,
    DevelopmentAccount(username: 'community-test1', password: defaultPassword),
    DevelopmentAccount(username: 'community-test2', password: defaultPassword),
  ];

  /// 按用户名找内置账号；找不到返回 null（登录页要提示「用户名或密码不正确」）。
  static DevelopmentAccount? findByUsername(String username) {
    for (final DevelopmentAccount account in all) {
      if (account.username == username) {
        return account;
      }
    }
    return null;
  }
}
