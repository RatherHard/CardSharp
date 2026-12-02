# 社区功能落地记录（M1–M12）

> 决策与共享库 schema 见 [decisions-community.md](decisions-community.md)；本文件只记各里程碑的落地细节、测试与实机验证。

## 六、落地进度

### M1 多账号 + 按用户分库 + 预置数据（已完成，2026-12-01）

- 三账号：`cardsharp/mobile/lib/features/auth/domain/development_account.dart`（`primary` = `test`，加 `community-test1` / `community-test2`）；假登录按清单校验（D13）。
- 登录页逐行列出三个账号、不自动填充：`cardsharp/mobile/lib/features/auth/presentation/login_page.dart`。
- 当前用户改为由登录态推导：`cardsharp/mobile/lib/core/storage/storage_providers.dart` 的 `currentUserIdProvider` 默认 `null`，由 `cardsharp/mobile/lib/main.dart` 覆盖。
- 本地库随登录用户开关：`cardsharp/mobile/lib/main.dart` 的 `appDatabaseProvider`（换人即关旧库开新库）；`cardsharp/mobile/lib/features/decks/application/decks_controller.dart` watch 仓储，换账号自动重拉书架（D1）。
- 每个内置账号首次登录预置 1 个卡片集（各 3 张卡）：`cardsharp/mobile/lib/features/decks/data/local_library_seed.dart`（D14 的本地部分）。

### M2 共享库 + 社区广场（已完成，2026-12-01）

- 共享库：`cardsharp/mobile/lib/features/community/data/community_database.dart`——`community_mock.db` 三表 `communityRepos` / `communityRepoCards` / `communityLinks`（schemaVersion 1），建库时预置两条空仓库（作者分别是两个社区测试账号，D14）。
- 组合根：`cardsharp/mobile/lib/main.dart` 新增 `communityDatabaseProvider`，**不随登录用户开关**（D15）；`communityRepositoryProvider` 在 `cardsharp/mobile/lib/core/di/repository_providers.dart` 声明端口，实现 `cardsharp/mobile/lib/features/community/data/local_community_repository.dart` 负责分页与 star / 下载 / fork 现算。
- 广场页：`cardsharp/mobile/lib/features/community/presentation/community_plaza_page.dart`，替换原社区占位屏（`cardsharp/mobile/lib/core/router/app_router.dart`）；列表 / 空态 / 错误重试齐全，点条目先提示「详情即将上线」（M3 才做详情）。
- 测试：`cardsharp/mobile/test/features/community/` 三个文件 10 例（建库种子、查询与计数、广场渲染/空态/错误态）；全量 246 例通过。
- 实机验证：三账号中任一账号登录后，社区 Tab 均能看到另外两个账号的占位仓库；重启 App 不重复写入占位仓库。

### M3 仓库详情 + star / 下载（已完成，2026-12-02；fork 部分已于 M6 删除）

- 详情页：`cardsharp/mobile/lib/features/community/presentation/community_repo_detail_page.dart`，顶层路由 `/repo/:repoId`（不在 shell 内，进详情后底栏隐藏）；头部封面 / 标题 / `@作者` / 卡数 / 收藏·下载 计数（M6 起无 Fork），下面是简介、动作按钮与卡片快照列表。
- star：只计收藏数，乐观更新后回滚失败提示（D6）；**M6 起自己的仓库也可收藏（D17）**。
- 下载：走 `ImportDeckUseCase`，`source_key = 仓库 id`，重复下载命中同一编号直接覆盖（D6）；本地已有同名卡片集时给「请先改名或删除」的专门提示。**M6 起详情页按钮文案为「添加到书架 / 已添加到书架」（D18）**。
- 测试：`cardsharp/mobile/test/features/community/` 增至 36 例；全量 274 例通过。

### M4 发布与推送（已完成，2026-12-02）

- 发布入口在卡片集详情页 AppBar：未发布时 `发布到社区`，已发布且是作者时 `推送更新`（`cardsharp/mobile/lib/features/community/presentation/publish_to_community_test.dart`）。
- 发布 = 本地 `Deck` + `Card` 快照写共享库（`version` 从 1 开始）；推送 = 整集覆盖 + `version + 1`（D2 / D3 手动推送）。
- 推送前必须先把卡片列表取全再提交，否则会把仓库推成 0 卡（详情页是独立路由，卡片没被预加载，真机踩过后已加回归测试）。

### M5 我的社区 + 双页入口 + 广场搜索栏（已完成，2026-12-02）

- 卡片 Tab 双页 `PageView`（书架 ↔ 我的社区，`decks_home_view.dart`，底部指示器可点）：**D20 已废止**，`decks_home_view.dart` 删除，改回单页书架。侧栏仍保留「我的社区」（D11）。
- 我的社区~~三段~~ **两段（M6 起）**：我的仓库 / 我 Star 的（`cardsharp/mobile/lib/features/community/presentation/my_community_page.dart`），空态、点行进仓库详情；内嵌页标题栏只留「我的社区 + 侧栏」，返回箭头已删除（回书架靠外层左滑，维护者 2026-12-02 要求）。
- 广场：单列列表（标题 / 简介 / 作者与卡片数 / 计数），顶部搜索框对已加载仓库按标题、简介、作者做本地过滤；原悬浮球方案已废弃（D12 改为搜索栏，接入后端后换全量搜索）。
- 测试：仓库详情 6 例、我的社区 2 例、广场 7 例、发布/推送 2 例、卡片 Tab 双页 3 例；全量 **273 例**通过（M6 后 270 例、M7 删双页后 267 例，见 M6/M7）。
- 实机验证（2026-12-02，emulator-5554）：test 发布「五十音」→ test1 在广场看到并 star（收藏 1）/ 下载到书架（当时还演示过 Fork，M6 已删除该能力）。（截图目录 `cardsharp-artifacts/evidence/2026-12-02-community-m3m5/`；M6 后的截图见 `2026-12-02-community-nofork/`）

### M6 删除 fork、统一「添加到书架」（已完成，2026-12-02）

- 领域/数据：`cardsharp/mobile/lib/features/community/domain/community_repo.dart` 去掉 `forkedFromRepoId` / `forkedFromVersion` / `forkCount`；`.../domain/community_repository.dart` 删 `fetchForkedRepos` / `forkRepo` / `bindSourceDeck` / `deleteRepo`，`CommunityFailure` 只剩 `notFound` / `notAuthor` / `alreadyPublished`（D16）。
- 数据实现：`cardsharp/mobile/lib/features/community/data/local_community_repository.dart` 同步删 fork 写入、去掉 star / 下载的「自己的仓库」守卫（D17）；共享库表里的 `forked_from_*` 列保留不迁移。
- 详情页：`cardsharp/mobile/lib/features/community/presentation/community_repo_detail_page.dart` 只留一个 `community_download_button`——不在书架时「添加到书架」，命中下载记录或作者本人的 `source_deck_id` 时显示「已添加到书架」并禁用（D18/D19）；删除 Fork / 推送按钮。
- 我的社区：`cardsharp/mobile/lib/features/community/presentation/my_community_page.dart` 改两段（我的仓库 / 我 Star 的），删 `mineForkReposProvider`。
- 广场：`.../presentation/widgets/community_plaza_row.dart` 去掉「自己的仓库」置灰逻辑，统计文案改为「收藏 x · 下载 y」。
- 测试：详情页 6 例（含自己的仓库可收藏、已添加到书架态）、我的社区 2 例、广场 7 例；全量 **270 例**通过，行覆盖率 **68.95%**。
- 实机验证（2026-12-02，emulator-5554）：广场列表无 Fork 字段；自己的仓库详情「已添加到书架」禁用、收藏可点（收藏 1）；test 的「五十音」→「添加到书架」确认后变「已添加到书架」、下载 1；书架出现该卡片集；我的社区两段正常。（截图目录 `cardsharp-artifacts/evidence/2026-12-02-community-nofork/`）
### M7 删除卡片页「我的社区」入口、广场改名（已完成，2026-12-02）

- 卡片页：删除 `cardsharp/mobile/lib/features/decks/presentation/decks_home_view.dart` 与其测试 `test/features/decks/presentation/decks_home_view_test.dart`；`cardsharp/mobile/lib/core/router/app_router.dart` 的 `/` 改回 `const ShelfPage()`（D20）。
- 「我的社区」入口只剩侧栏 `drawer_my_community_button`（`/mine`，shell 内），页面本身不变。
- 改名：`cardsharp/mobile/lib/core/l10n/app_strings.dart` 的 `tabCommunity` 改为「社区广场」，底部 Tab 与广场标题同步；广场空态/错误文案改为「社区广场还没有仓库」「社区广场加载失败」。
- 测试：删双页 3 例后全量 **267 例**通过，format / analyze 干净。
- 实机验证（emulator-5554）：书架页无页码点；底部 Tab 显示「社区广场」；广场标题「社区广场」；侧栏「我的社区」仍可达。（截图目录 `cardsharp-artifacts/evidence/2026-12-02-community-nofork/`：15-shelf-no-pager.png、16-plaza-renamed.png、17-mine-from-drawer.png）

### M8 卡片页恢复「书架 ↔ 收藏」双页（已完成，2026-12-02）

- 新增 `cardsharp/mobile/lib/features/community/presentation/favorite_repos_page.dart`：`FavoriteReposPage` 读 `mineStarReposProvider`（我 Star 的仓库），头部「收藏 + 侧栏按钮」（`favorites_drawer_button`），列表 Key `favorites_list`、空态 `favorites_empty`、错误态 `favorites_error` / `favorites_retry`，点行进 `/repo/:repoId`。
- 恢复 `cardsharp/mobile/lib/features/decks/presentation/decks_home_view.dart`（`PageView` + `_KeepAlivePage` + 页码点 `decks_pager_shelf` / `decks_pager_favorites`，标签「书架 / 收藏」），第 2 页换成 `FavoriteReposPage`；`cardsharp/mobile/lib/core/router/app_router.dart` 的 `/` builder 改为 `const DecksHomeView()`。
- `cardsharp/mobile/lib/features/community/presentation/my_community_page.dart` 简化：去掉 `asRoute` 与内嵌标题栏，只保留独立路由形态（`MyCommunityPage` = Scaffold + 两段 Tab）。
- 文案：`app_strings_community.dart` 新增 `communityPagerShelf/communityPagerFavorites/communityFavoritesTitle/communityFavoritesEmptyTitle/communityFavoritesEmptySubtitle/communityFavoritesFailed`。
- 测试：`test/features/decks/presentation/decks_home_view_test.dart` 4 例 + `test/features/community/presentation/favorite_repos_page_test.dart` 2 例；全量 **273 例**通过。
- 实机验证（emulator-5554）：书架页底部出现「书架 / 收藏」页码点；左滑到收藏页，列出当前账号 Star 过的 3 个仓库，点页码点可切回。（截图 `cardsharp-artifacts/evidence/2026-12-02-community-nofork/18-shelf-with-pager.png`、`19-favorites-page.png`）

### M9 侧栏「我的社区」改名「我的仓库」（已完成，2026-12-02）

- 页面：新增 `cardsharp/mobile/lib/features/community/presentation/my_repos_page.dart`（`MyReposPage`，AppBar 标题「我的仓库」，读 `mineOwnReposProvider`；列表 Key `my_repos_list`、刷新 `my_repos_refresh`、空态 `my_repos_empty`、错误 `my_repos_error` / `my_repos_retry`，点行进 `/repo/:repoId`），删除 `my_community_page.dart` 与其测试。
- 入口：`cardsharp/mobile/lib/features/shell/presentation/app_drawer.dart` 条目改 `drawer_my_repos_button` / `AppStrings.drawerMyRepos`；`app_strings.dart` 的 `drawerMyCommunity` 改为 `drawerMyRepos = '我的仓库'`；`app_router.dart` 的 `/mine` builder 改为 `const MyReposPage()`。
- 文案：`app_strings_community.dart` 的 `communityMineTitle` 改为「我的仓库」、`communityMineFailed` 改为「我的仓库加载失败」，删 `communityMineTabOwn` / `communityMineTabStars` / `communityMineEmptyStars`。
- 测试：`test/features/community/presentation/my_repos_page_test.dart` 2 例（只展示我发布的仓库、空态）；全量 **273 例**通过，format / analyze 干净。
- 实机验证（emulator-5554）：侧栏条目显示「我的仓库」；点进 `/mine` 页面只列当前账号发布的仓库，无「我 Star 的」段。（截图 `cardsharp-artifacts/evidence/2026-12-02-community-nofork/22-drawer-my-repos.png`、`23-my-repos-page.png`）

### M10 卡片集社区状态与身份对应（已完成，2026-12-02）

- 领域：新增 `cardsharp/mobile/lib/features/community/domain/community_deck_state.dart`（`CommunityDeckStatus{unpublished,published,downloadedFromOther,downloadedFromSelf}` + `CommunityDeckState`，含 `canPublish` / `canPush` / `isDownloaded` / `sourceAuthor`）。
- 接口：`cardsharp/mobile/lib/features/community/domain/community_repository.dart` 新增 `Future<CommunityDeckState> fetchDeckState(String deckId, {required String userId})`。
- 本地实现：`.../data/local_community_repository.dart` 先按 `source_deck_id` 找自己发布的仓库（→ published），找不到再按 `community_links.local_deck_id`（kind=download）找来源仓库，作者是自己 → downloadedFromSelf、否则 downloadedFromOther，都没有 → unpublished（D23，认 id 不认名字）。
- provider：`.../application/community_providers.dart` 用 `deckCommunityStateProvider`（family，读 `communityUserIdProvider`）替换原 `publishedRepoForDeckProvider`。
- 详情页：`cardsharp/mobile/lib/features/decks/presentation/deck_detail_page.dart` 头部下加 `_CommunityStatus`（Key `deck_community_status`，下载态附来源行 Key `deck_community_source`）；右上角社区按钮三态——未推送→发布（`Icons.public`）、自己的仓库→推送（`cloud_upload_outlined`）、他人下载副本→禁用（`cloud_off_outlined`，tooltip「他人仓库：本地改动只能提交 PR（PR 暂未开放）」）。
- 文案：`app_strings_community.dart` 新增 `communityStatusLocal/communityStatusPublished(v)/communityStatusDownloadedOther/communityStatusDownloadedSelf/communitySourceLine(title,author)/communityPushRequiresPr`。
- 测试：`test/features/community/data/local_community_repository_test.dart` +5 例（未推送 / 已发布 / 他人下载 / 自己下载 / 两个同名同内容不同作者 → 两条仓库）；新增 `test/features/community/presentation/deck_community_state_test.dart` 4 例；全量 **282 例**通过，format / analyze 干净。
- 实机验证（emulator-5554）：test 发布「五十音」→ 状态行「已上传到社区 · v1」、按钮变推送；切 community-test1 从广场「添加到书架」→ 书架副本详情显示「来自社区」「来源：五十音 · 清音入门 · @test」，社区按钮禁用并提示只能提交 PR；新建的 LocalOnlyDeck 显示「本地未推送」。（截图目录 `cardsharp-artifacts/evidence/2026-12-02-community-identity/`：02/03/07/10）

### M11 下载副本固定、去掉「导入封面」（已完成，2026-12-02）

- `cardsharp/mobile/lib/features/decks/presentation/deck_detail_page.dart` 的 AppBar 动作里，「导入封面」改为只在非社区下载时显示（`if (!communityState.isDownloaded)`）；从社区下载的副本（他人或自己的仓库副本）不再能本地换封面。
- 本地卡片集（未推送 / 已上传）仍保留「导入封面」；自己的仓库内容变化后照常走「推送更新」（D24）。
- 测试：`test/features/community/presentation/deck_community_state_test.dart` 4 例各补断言（本地未推送、已上传有「导入封面」；他人下载、自己下载的副本没有）；全量 **282 例**通过，format / analyze 干净。
- 实机（emulator-5554）：community-test1 点开从 test 下载的「五十音」→ 动作区只有禁用的云图标 + 「多选」，没有「导入封面」；点开自己的「环境篇」（已上传 v1）→ 仍有「导入封面」与「推送更新」。（截图 `11-shelf-after-cover-fix.png`、`12-downloaded-no-cover-import.png`、`13-own-published-has-cover-import.png`）

### M12 「我的仓库」列表加状态（已完成，2026-12-02）

- `cardsharp/mobile/lib/features/community/presentation/widgets/community_repo_row.dart` 新增可选 `statusLine`（Key `repo_status_<repoId>`，primary 色）。
- `cardsharp/mobile/lib/features/community/presentation/my_repos_page.dart` 用 `_MyRepoRow` 计算状态：默认 `已上传到社区 · vN`（取 `repo.version`）；若 `sourceDeckId` 对应本地卡片集已不在书架（`decksControllerProvider` 的列表里找不到）则显示 `本地卡片集已删除`；书架加载中先按已上传显示，避免闪提示（D25）。
- 文案：`app_strings_community.dart` 新增 `communityStatusLocalDeckMissing = '本地卡片集已删除'`。
- 测试：`test/features/community/presentation/my_repos_page_test.dart` 增断言（状态行文案、`repo_status_repo-own` Key、「本地卡片集已删除」用例），并补 deck/card 仓储 override；全量 **283 例**通过，format / analyze 干净。
- 实机（emulator-5554）：侧栏 → 我的仓库，两条仓库都显示 `已上传到社区 · v1`（截图 `14-my-repos-with-status.png`）。
- 随后维护者要求「点开仓库后的页面也要同步」：`cardsharp/mobile/lib/features/community/presentation/community_repo_detail_page.dart` 对自己的仓库在简介下方加同样的状态行（Key `repo_detail_status`）——`已上传到社区 · vN`，源卡片集已删时显示 `本地卡片集已删除`；他人仓库不显示（作者/版本已在头部与卡片列表旁）。测试 `community_repo_detail_page_test.dart` 增 1 例（7 例），实机截 `15-repo-detail-status.png`。

### M13 tidy：状态规则与列表骨架收口（已完成，2026-12-02）

- 状态文案计算收成唯一出处 `cardsharp/mobile/lib/features/community/presentation/widgets/community_repo_status.dart` 的 `communityRepoStatusText`（原来 `my_repos_page.dart` 与 `community_repo_detail_page.dart` 各一份）；状态行 UI 收成 `CommunityRepoStatusLine`。
- 「收藏」页与「我的仓库」页的加载/错误/空态/列表骨架收成 `widgets/community_repo_list.dart` 的 `CommunityRepoListShell`，两页只传数据源、行与 Key。
- 删除未被引用的文案 `communityDetailNotFound`、`communityMineRetry`；修过期注释（广场「Fork」字样、路由「社区占位 Tab」）。
- 门禁：284 例全过，format / analyze 干净。

### 待做

PR（D5 暂缓）；fork（D16 明确不做）；搜索正式实现；社区仓库下架 / 编辑简介；接后端时用 `HttpCommunityRepository` 替换 `LocalCommunityRepository`，页面与 provider 不动。
