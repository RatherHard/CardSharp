part of 'app_strings.dart';

/// 社区相关文案（见 docs/decisions-community.md）。
///
/// 单独拆 part 文件：pp_strings.dart 已接近单文件 20 KB 的门禁线
/// （.githooks/pre-commit），社区文案按功能隔离，改社区只动这里。
abstract final class AppStringsCommunity {
  // ---------------------------------------------------------------- 社区
  static const String communityEmptyTitle = '社区还没有仓库';
  static const String communityEmptySubtitle = '把卡片集发布到社区后，这里会显示公开仓库';
  static const String communityLoadErrorTitle = '社区加载失败';
  static const String communityLoadErrorRetry = '点此重试';
  static const String communityRepoNoDescription = '这个仓库还没有简介';
  static const String communityDetailComingSoon = '仓库详情即将上线';

  /// 仓库条目的一行元信息：作者 + 卡片数，例如「community-test1 · 3 张卡片」。
  static String communityRepoMeta(String author, int cardCount) =>
      '$author · ${AppStrings.deckCardCount(cardCount)}';

  /// 仓库条目的社交计数，例如「收藏 2 · 下载 1 · Fork 0」。
  static String communityRepoStats(int stars, int downloads, int forks) =>
      '收藏 $stars · 下载 $downloads · Fork $forks';

  // ---------------------------------------------------------------- 社区仓库详情
  static const String communityDetailAuthorPrefix = '@';
  static const String communityDetailTitle = '仓库详情';
  static const String communityDetailNotFound = '仓库不存在或已删除';
  static const String communityDetailLoadFailed = '仓库加载失败';
  static const String communityDetailCardsTitle = '卡片列表';
  static const String communityDetailEmptyCards = '这个仓库还没有卡片';
  static const String communityDetailEmptyCardsHint = '作者推送内容后会出现在这里';
  static const String communityDetailStar = '收藏';
  static const String communityDetailStarred = '已收藏';
  static const String communityDetailDownload = '下载到书架';
  static const String communityDetailDownloaded = '已下载到书架';
  static const String communityDetailFork = 'Fork';

  /// Fork 出来的本地卡片集标题：加后缀，避免与「下载到书架」的同名副本撞名。
  static String communityForkDeckTitle(String title) => '$title · Fork';
  static const String communityDetailOwnHint = '这是你自己发布的仓库，不能收藏/下载/Fork';
  static const String communityStarFailed = '收藏失败，请重试';

  /// 详情页版本行，例如「v2 · community-test1」。
  static String communityDetailVersion(int version, String author) => 'v$version · $author';

  // ---------------------------------------------------------------- 社区操作确认
  static const String communityPublishAction = '发布到社区';
  static const String communityPushAction = '推送更新';
  static const String communityPublishTitle = '发布到社区';
  static const String communityPushTitle = '推送更新';

  static String communityPublishConfirm(String title) =>
      '把「$title」发布到社区，其他账号就能看到并下载。发布后继续改本地内容，可以用「推送更新」同步。';

  static String communityPushConfirm(String title) => '把当前卡片内容推送到社区仓库「$title」？版本号会 +1，已有下载者可以重新下载。';

  static const String communityPublishSuccess = '已发布到社区';
  static const String communityPushSuccess = '已推送更新';
  static const String communityPublishFailed = '发布失败，请重试';
  static const String communityPushFailed = '推送失败，请重试';
  static const String communityAlreadyPublished = '这个卡片集已发布过，请改用「推送更新」';
  static const String communityDownloadTitle = '下载到书架';

  static String communityDownloadConfirm(String title) => '把「$title」下载到本地书架？下载后可以离线查看，重复下载会整条覆盖。';

  static const String communityDownloadSuccess = '已下载到书架';
  static const String communityDownloadDuplicateTitle = '书架里已有同名卡片集，请先改名或删除后再下载';
  static const String communityDownloadFailed = '下载失败，请重试';
  static const String communityForkTitle = 'Fork 仓库';

  static String communityForkConfirm(String title) => '把「$title」Fork 到你名下？之后可以随意改自己的副本，不影响原作者。';

  static const String communityForkSuccess = '已 Fork，去「我的社区」看看';
  static const String communityForkFailed = 'Fork 失败，请重试';
  static const String communityOwnRepoHint = '不能对自己发布的仓库执行该操作';

  // ---------------------------------------------------------------- 我的社区
  static const String communityMineTitle = '我的社区';
  static const String communityMineTabOwn = '我的仓库';
  static const String communityMineTabForks = '我 Fork 的';
  static const String communityMineTabStars = '我 Star 的';
  static const String communityMineEmptyOwn = '还没有发布过仓库';
  static const String communityMineEmptyForks = '还没有 Fork 过仓库';
  static const String communityMineEmptyStars = '还没有 Star 过仓库';
  static const String communityMineEmptySubtitle = '去社区广场逛逛，或把书架上的卡片集发布出去';
  static const String communityMineBackToShelf = '返回书架';
  static const String communityMineMenuTooltip = '侧栏';
  static const String communityMineFailed = '我的社区加载失败';
  static const String communityMineRetry = '重试';

  // ---------------------------------------------------------------- 书架/社区双页
  static const String communityPagerShelf = '书架';
  static const String communityPagerMine = '我的社区';

  // ---------------------------------------------------------------- 广场搜索
  static const String communitySearchHint = '搜索仓库、简介或作者';
  static const String communitySearchEmptyTitle = '没有找到匹配的仓库';
  static const String communitySearchEmptySubtitle = '换个关键词试试';
}
