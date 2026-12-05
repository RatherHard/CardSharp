part of 'app_strings.dart';

/// 社区相关文案（见 docs/decisions-community.md）。
///
/// 单独拆 part 文件：app_strings.dart 已接近单文件 20 KB 的门禁线
/// （.githooks/pre-commit），社区文案按功能隔离，改社区只动这里。
abstract final class AppStringsCommunity {
  // ---------------------------------------------------------------- 社区
  static const String communityEmptyTitle = '社区广场还没有仓库';
  static const String communityEmptySubtitle = '把卡片集发布到社区广场后，这里会显示公开仓库';
  static const String communityLoadErrorTitle = '社区广场加载失败';
  static const String communityLoadErrorRetry = '点此重试';
  static const String communityRepoNoDescription = '这个仓库还没有简介';

  /// 仓库条目的一行元信息：作者 + 卡片数，例如「community-test1 · 3 张卡片」。
  static String communityRepoMeta(String author, int cardCount) =>
      '$author · ${AppStrings.deckCardCount(cardCount)}';

  /// 仓库条目的社交计数，例如「收藏 2 · 下载 1」。
  static String communityRepoStats(int stars, int downloads) => '收藏 $stars · 下载 $downloads';

  // ---------------------------------------------------------------- 社区仓库详情
  static const String communityDetailAuthorPrefix = '@';
  static const String communityDetailTitle = '仓库详情';
  static const String communityDetailLoadFailed = '仓库加载失败';
  static const String communityDetailCardsTitle = '卡片列表';
  static const String communityDetailEmptyCards = '这个仓库还没有卡片';
  static const String communityDetailEmptyCardsHint = '作者推送内容后会出现在这里';
  static const String communityDetailStar = '收藏';
  static const String communityDetailStarred = '已收藏';
  static const String communityDetailAddToShelf = '添加到书架';
  static const String communityDetailAddedToShelf = '已添加到书架';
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
  static const String communityNotAuthor = '这不是你发布的仓库，无法推送更新';
  static const String communityAlreadyPublished = '这个卡片集已发布过，请改用「推送更新」';
  static const String communityAddToShelfTitle = '添加到书架';
  static const String communityPushRequiresPr = '他人仓库：本地改动只能提交 PR（PR 暂未开放）';

  static String communityAddToShelfConfirm(String title) => '把「$title」添加到本地书架？之后可以离线查看。';

  static const String communityAddToShelfSuccess = '已添加到书架';
  static const String communityAddToShelfDuplicateTitle = '书架里已有同名卡片集，请先改名或删除后再添加';
  static const String communityAddToShelfFailed = '添加失败，请重试';

  // ---------------------------------------------------------------- 我的仓库
  static const String communityMineTitle = '我的仓库';
  static const String communityMineEmptyOwn = '还没有发布过仓库';
  static const String communityMineEmptySubtitle = '去社区广场逛逛，或把书架上的卡片集发布出去';
  static const String communityMineMenuTooltip = '侧栏';
  static const String communityMineFailed = '我的仓库加载失败';

  // ---------------------------------------------------------------- 卡片页分页
  static const String communityPagerShelf = '书架';
  static const String communityPagerFavorites = '收藏';

  // ---------------------------------------------------------------- 收藏（我 Star 的仓库）
  static const String communityFavoritesTitle = '收藏';
  static const String communityFavoritesEmptyTitle = '还没有收藏过仓库';
  static const String communityFavoritesEmptySubtitle = '在社区广场点星标，收藏的仓库会出现在这里';
  static const String communityFavoritesFailed = '收藏加载失败';

  // ---------------------------------------------------------------- 卡片集社区状态
  static const String communityStatusLocal = '本地未推送';

  static String communityStatusPublished(int version) => '已上传到社区 · v$version';

  static const String communityStatusDownloadedOther = '来自社区';
  static const String communityStatusDownloadedSelf = '来自社区（自己的仓库）';

  /// 「我的仓库」行专用：仓库还在，但对应的本地卡片集已经不在了。
  static const String communityStatusLocalDeckMissing = '本地卡片集已删除';

  /// 下载副本的来源行：仓库名 + 作者。
  static String communitySourceLine(String repoTitle, String author) => '来源：$repoTitle · @$author';

  // ---------------------------------------------------------------- 广场搜索
  static const String communitySearchHint = '搜索仓库、简介或作者';
  static const String communitySearchEmptyTitle = '没有找到匹配的仓库';
  static const String communitySearchEmptySubtitle = '换个关键词试试';

  /// 搜索结果分区标题（作者与卡片集分开，和首页搜索一致）。
  static const String communitySectionAuthors = '作者';
  static const String communitySectionRepos = '卡片集';

  /// 搜索结果里作者行的副标题。
  static const String communityAuthorOpenHint = '查看这位创作者的卡片集';

  // ---------------------------------------------------------------- 自己的仓库
  /// 详情页：自己发布的仓库，说清归属（避免误以为是从社区下载的）。
  static String communityOwnRepoLine(int version) => '这是你发布的仓库 · v';

  /// 自己仓库的副本还在书架时的按钮文案。
  static const String communityOwnShelfPresent = '本地已有这份卡片集';

  /// 自己仓库的副本没了：允许取回一份。
  static const String communityOwnShelfRestore = '取回到书架';

  /// 用例层守卫的错误文案。
  static const String communitySelfStarForbidden = '不能收藏自己发布的仓库';

  // ---------------------------------------------------------------- 创作者主页
  static const String communityAuthorEmptyTitle = '这位创作者还没有发布卡片集';
  static const String communityAuthorEmptySubtitle = '等他发布新内容后再来看看';
  static const String communityAuthorLoadErrorTitle = '作者主页加载失败';

  /// 行内星标的 tooltip。
  static const String communityStarTooltip = '收藏';

  /// 作者主页顶部：已发布几个。
  static String communityAuthorRepoCount(int count) => '已发布 $count 个卡片集';

  /// 列表行里作者名后面的卡片数（作者名单独可点，所以拆成两段文案）。
  static String communityAuthorCountInline(int cardCount) =>
      ' · ${AppStrings.deckCardCount(cardCount)}';

  /// 详情页作者行：`作者：xxx`（可点进创作者主页）。
  static String communityDetailAuthorLine(String author) => '作者：$author';
}
