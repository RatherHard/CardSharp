import 'community_repo.dart';

/// 本地卡片集在社区里的状态。
///
/// 与「卡片集名字」无关：对应关系靠 `community_repos.source_deck_id`
/// （发布时写入）与 `community_links.local_deck_id`（下载时写入）建立。
enum CommunityDeckStatus {
  /// 只在本机，还没发布到社区。
  unpublished,

  /// 自己发布过（本页的卡片集就是社区仓库的源），可直接推送更新。
  published,

  /// 从社区下载的、作者是别人；本地改动只能提交 PR，不能直接推送。
  downloadedFromOther,

  /// 从社区下载的、作者是自己；仍可直接推送到对应仓库。
  downloadedFromSelf,
}

/// 一张本地卡片集对应的社区状态（一一对应到某条社区仓库，可能是空）。
class CommunityDeckState {
  const CommunityDeckState({required this.status, this.repo});

  const CommunityDeckState.unpublished() : status = CommunityDeckStatus.unpublished, repo = null;

  final CommunityDeckStatus status;

  /// 对应的社区仓库；[status] 为 unpublished 时为 null。
  final CommunityRepo? repo;

  /// 能否发布成新仓库（仅本地未推送）。
  bool get canPublish => status == CommunityDeckStatus.unpublished;

  /// 能否推送更新（自己发布的，或下载自自己仓库的副本）。
  bool get canPush =>
      status == CommunityDeckStatus.published || status == CommunityDeckStatus.downloadedFromSelf;

  /// 是否是「从社区添加到书架」的副本。
  bool get isDownloaded =>
      status == CommunityDeckStatus.downloadedFromOther ||
      status == CommunityDeckStatus.downloadedFromSelf;

  /// 下载副本的作者是不是自己（决定能不能推送）。
  String? get sourceAuthor => repo?.authorName;
}
