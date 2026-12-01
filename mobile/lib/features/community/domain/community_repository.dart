import '../../../core/network/page.dart';
import 'community_repo.dart';

/// 社区仓储端口（`core/di/repository_providers.dart` 里声明实现注入）。
///
/// 本轮是「本地模拟后端」：`LocalCommunityRepository` 读写跨账号共享库
/// `community_mock.db`；接真后端时新增 `HttpCommunityRepository` 并换组合根即可，
/// 页面与用例不用动。
///
/// 分页沿用后端契约（`docs/03` §6.1）：游标是不透明字符串，这里仍按
/// 偏移量编码（与本地卡片集仓储一致），接后端后换成后端游标即可。
abstract interface class CommunityRepository {
  /// 广场列表：只含未下架的仓库，按更新时间倒序。
  Future<PagedResult<CommunityRepo>> fetchRepos({String? cursor, int limit = 20});
}
