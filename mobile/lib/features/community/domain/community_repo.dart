/// 社区广场里的一个仓库（对应共享库 `community_repos` 一行 + 关联计数）。
///
/// 一个仓库 = 一个卡片集的快照（决策 D2）；「刷新计数」的 star / 下载 / fork
/// 都不存在仓库行里，而是按 `community_links` / `forked_from_repo_id` 现算，
/// 所以这里单独带三个只读计数字段，界面不用再查一次。
class CommunityRepo {
  const CommunityRepo({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.description,
    required this.color,
    required this.cardCount,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.sourceDeckId,
    this.forkedFromRepoId,
    this.forkedFromVersion,
    this.starCount = 0,
    this.downloadCount = 0,
    this.forkCount = 0,
    this.starredByMe = false,
  });

  final String id;

  /// 作者登录名（本期作者名与登录名相同，见决策 D13）。
  final String authorId;

  /// 作者展示名。留成独立字段，是为了以后能改昵称而不动登录名。
  final String authorName;

  final String title;

  /// 仓库简介，即「README」（决策 D8）。
  final String description;

  /// 卡片集颜色 `#RRGGBB`，与本地 `Deck.color` 同口径。
  final String color;

  /// 发布时快照的卡片数（仓库里真实有几张卡，以 `community_repo_cards` 为准）。
  final int cardCount;

  /// 每次推送 +1；页面只展示「更新于」，不展示版本号（决策 D8）。
  final int version;

  final DateTime createdAt;
  final DateTime updatedAt;

  /// 发布来源的本地卡片集 id；下载/fork 后绑定，用于「推送更新」找回本地集。
  final String? sourceDeckId;

  /// fork 来源仓库 id；`null` 表示这是原创仓库。
  final String? forkedFromRepoId;

  final int? forkedFromVersion;

  final int starCount;
  final int downloadCount;
  final int forkCount;

  /// 当前登录用户是否已 star 这个仓库（关系表里存在 kind=star 的行）。
  final bool starredByMe;

  /// 是否是当前登录用户发布的仓库（广场里自己的仓库不对自己显示 star 按钮）。
  bool isOwnedBy(String? userId) => userId != null && userId == authorId;

  /// 只用于 star 的乐观更新：先改计数与图标，失败时整体回滚。
  CommunityRepo copyWith({int? starCount, bool? starredByMe}) => CommunityRepo(
    id: id,
    authorId: authorId,
    authorName: authorName,
    title: title,
    description: description,
    color: color,
    cardCount: cardCount,
    version: version,
    createdAt: createdAt,
    updatedAt: updatedAt,
    sourceDeckId: sourceDeckId,
    forkedFromRepoId: forkedFromRepoId,
    forkedFromVersion: forkedFromVersion,
    starCount: starCount ?? this.starCount,
    downloadCount: downloadCount,
    forkCount: forkCount,
    starredByMe: starredByMe ?? this.starredByMe,
  );
}
