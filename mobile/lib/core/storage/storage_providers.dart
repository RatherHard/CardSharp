import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 当前登录用户 id：本地缓存的「分库键」。未登录时为 null。
///
/// 声明在 core，但**由组合根 `main.dart` 覆盖**（它把登录态推导成用户 id）：
/// core 层不能反向依赖 auth feature，所以这里只留一个空默认值。
/// 接后端后改成从 JWT 取用户 id，数据库文件名与仓储会自动跟着变。
final Provider<String?> currentUserIdProvider = Provider<String?>((Ref ref) => null);

/// 把用户 id 转成安全的文件名片段。
///
/// 真实用户 id 可能是邮箱/UUID，直接拼进路径会遇到 `/`、空格、中文；
/// 这里只保留 `[A-Za-z0-9_-]`，其余字符用稳定的哈希兜底。
String databaseFileNameFor(String userId) {
  final String sanitized = userId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
  if (sanitized.isNotEmpty) {
    return 'cache_$sanitized.db';
  }
  // FNV-1a：跨进程稳定，避免使用 String.hashCode（不同运行可能不同）。
  int hash = 0x811C9DC5;
  for (final int code in userId.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return 'cache_${hash.toRadixString(16)}.db';
}
