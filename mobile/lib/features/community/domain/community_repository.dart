import '../../../core/network/page.dart';
import '../../cards/domain/card.dart';
import 'community_repo.dart';
import 'community_repo_card.dart';
import 'community_repo_draft.dart';

/// 社区数据源的失败原因。与 `DeckFailure` / `AuthFailure` 同一套约定：
/// 领域层只描述「哪种失败」，中文文案归展示层。
enum CommunityFailure {
  /// 仓库不存在或已下架。
  notFound,

  /// 操作别人的仓库（推送、下架等只有作者能做的事）。
  notAuthor,

  /// 这份本地卡片集已经发布过（同一 `sourceDeckId` 只能有一个仓库）。
  alreadyPublished,

  /// 对自己的仓库做 star / 下载 / fork。
  ownRepo,
}

/// 社区操作失败。
class CommunityException implements Exception {
  const CommunityException(this.failure);

  final CommunityFailure failure;

  @override
  String toString() => 'CommunityException: $failure';
}

/// 当前用户对某个仓库的操作状态（详情页一次性取回，避免三次查询）。
class CommunityViewerState {
  const CommunityViewerState({this.starred = false, this.downloadedDeckId});

  /// 是否已 star。
  final bool starred;

  /// 下载到本机书架后的卡片集 id；null 表示还没下载过。
  final String? downloadedDeckId;
}

/// 社区仓储端口（`core/di/repository_providers.dart` 里声明实现注入）。
///
/// 本轮是「本地模拟后端」：`LocalCommunityRepository` 读写跨账号共享库
/// `community_mock.db`；接真后端时新增 `HttpCommunityRepository` 并换组合根即可，
/// 页面与用例不用动。
///
/// 分页沿用后端契约（`docs/03` §6.1）：游标是不透明字符串，这里仍按
/// 偏移量编码（与本地卡片集仓储一致），接后端后换成后端游标即可。
abstract interface class CommunityRepository {
  /// 广场：全部未下架仓库，按「更新于」倒序分页。
  ///
  /// [viewerId] 非空时顺带算出每条是否已被该用户 star（卡片上的收藏图标要用）。
  Future<PagedResult<CommunityRepo>> fetchRepos({String? cursor, int limit = 20, String? viewerId});

  /// 单个仓库；不存在或已下架时抛 [CommunityFailure.notFound]。
  Future<CommunityRepo> fetchRepo(String repoId, {String? viewerId});

  /// 仓库里的卡片快照，按 `sort_order` 升序。
  Future<List<CommunityRepoCard>> fetchRepoCards(String repoId);

  /// 「我的仓库」：当前用户发布的原创仓库（不含 fork），按更新倒序。
  Future<List<CommunityRepo>> fetchOwnedRepos(String authorId, {String? viewerId});

  /// 「我 fork 的」：当前用户 fork 出来的仓库，按更新倒序。
  Future<List<CommunityRepo>> fetchForkedRepos(String authorId, {String? viewerId});

  /// 「我 star 的」：当前用户收藏过的仓库，按收藏时间倒序。
  Future<List<CommunityRepo>> fetchStarredRepos(String userId);

  /// 按作者本地卡片集 id 找已发布的仓库；没发布过返回 null。
  Future<CommunityRepo?> findRepoBySourceDeckId(String sourceDeckId);

  /// 当前用户对某仓库的 star / 下载状态。
  Future<CommunityViewerState> fetchViewerState(String repoId, {required String userId});

  /// 发布：把一份本地卡片集快照写成公开仓库（版本从 1 开始）。
  ///
  /// 同一 [CommunityRepoDraft.sourceDeckId] 已发布过时抛
  /// [CommunityFailure.alreadyPublished]。
  Future<CommunityRepo> publishRepo(CommunityRepoDraft draft);

  /// 推送更新：作者把自己的本地内容覆盖到已有仓库，`version` +1。
  ///
  /// 只更新内容与简介，**不改仓库名**（仓库名以发布那一刻为准，本轮不做重命名）；
  /// [authorId] 不是仓库作者时抛 [CommunityFailure.notAuthor]。
  Future<CommunityRepo> pushRepo(
    String repoId, {
    required String authorId,
    required String description,
    required String color,
    required String cardType,
    required Map<String, dynamic> config,
    required List<CardFields> cards,
  });

  /// fork：复制一份仓库快照给 [newAuthorId]（新仓库 `version` 从 1 开始）。
  ///
  /// fork 自己的仓库时抛 [CommunityFailure.ownRepo]。
  Future<CommunityRepo> forkRepo(
    String repoId, {
    required String newAuthorId,
    required String newAuthorName,
  });

  /// 把 fork 出来的新仓库与作者本地卡片集绑定（fork 下载完拿到 deck id 后调用）。
  Future<void> bindSourceDeck(String repoId, String sourceDeckId);

  /// 删除仓库（连带它的卡片与互动记录）。
  ///
  /// 只用于回滚半成品：fork 先建仓库、再导入本地卡片集，导入失败时要把仓库删掉，
  /// 否则会留下一条「没有本地卡片集」的孤儿 fork。正常下架流程不在本轮范围。
  Future<void> deleteRepo(String repoId);

  /// star / 取消 star，返回更新后的仓库（计数已重算）。
  ///
  /// star 自己的仓库时抛 [CommunityFailure.ownRepo]。
  Future<CommunityRepo> setStar(String repoId, {required String userId, required bool starred});

  /// 记录一次下载（唯一键去重，重复下载只更新落地的卡片集 id）。
  ///
  /// 下载自己的仓库时抛 [CommunityFailure.ownRepo]。
  Future<void> recordDownload(String repoId, {required String userId, required String localDeckId});
}
