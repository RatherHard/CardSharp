# 社区功能决策记录（2026-12-01）

> 状态：已落地。已定 22 条（D4/D9/D10/D11 已被 D16/D20/D22 废止或改写），共享库 schema 已由维护者批准（「都同意，开工吧」）；M1–M9（多账号/分库/种子 → 共享库+广场 → 详情+star/下载 → 发布/推送 → 我的社区+双页+广场搜索栏 → 删除 fork、统一「添加到书架」 → 删卡片页我的社区、广场改名 → 书架↔收藏双页 → 我的仓库）代码与实机验证均已完成，PR 与正式搜索仍待做。
> 背景：`docs/02` / `docs/03` 把社区划在 MVP 外（V2）；本轮由维护者决定提前落地。
> 范围：只做社区功能；后端另开一轮，本轮用「本地模拟后端」把界面与交互跑通。

## 一、已定

| # | 结论 | 理由 |
| --- | --- | --- |
| D1 | 三个内置账号，权限对等，各自独立本地库、各自有内置卡片集；切换方式=退出后重新输入登录 | 每个账号数据完全隔离，才能演示「别人的仓库」 |
| D2 | 一个仓库 = 一个卡片集（1:1）；可以先建空仓，再持续推送更新 | 参照 GitHub 仓库 |
| D3 | 本地改动不自动同步，必须手动「推送」才进仓库 | 参照 GitHub push |
| D4 | ~~fork 副本显示在「我的社区」页；向他人 main 提交改动需要 PR~~ → **已废止**（D16：不做 fork） | 参照 GitHub fork；维护者 2026-12-02 要求删除 fork |
| D5 | PR 功能本轮搁置（不建表、不做页面） | 维护者：不急着做 |
| D6 | star 只统计收藏数；「下载」是独立按钮 | 维护者指定 |
| D7 | 不做私密仓库：本地没发布=相当于私密，发布即公开 | 维护者指定 |
| D8 | README 展示=卡片集简介；分支、提交历史都不做 | 维护者指定 |
| D9 | 浏览他人内容、star / 下载动作在「社区」Tab（广场）内完成（D16 起无 fork） | 维护者指定 |
| D10 | ~~看自己的仓库、star 的，都在「卡片」内完成（卡片页左滑进「我的社区」）~~ **已由 D20 废止**：改回只走侧栏「我的社区」 | 维护者指定，后被 D20 取代 |
| D11 | ~~「我的社区」页入口两处：卡片页左滑、侧栏「我的」~~ → **D20 起入口只剩侧栏；D22 起改名「我的仓库」** | 维护者要求侧栏加入口；D20 删掉卡片页左滑 |
| D12 | 搜索本轮只做广场顶部搜索栏（对已加载仓库做本地过滤），不接后端搜索（原悬浮球方案已废弃） | 维护者：搜索以后由 agent 代劳 |
| D13 | 三个账号用户名 `community-test1` / `community-test2` / `test`，密码统一 `123456`；登录页列出但不自动填充 | 维护者同意 |
| D14 | 社区广场预置两条空仓库做种子（作者为两个测试账号）；每个账号本地各预置一个空卡片集占位 | 维护者：预置 |
| D15 | 社区数据落一个跨账号共享的独立本地库（新增 Drift 库，schema 见 §三） | 不共享就没有「别人看到我上传的仓库」 |
| D16 | 不做 fork：删除全链路（表列 / 接口 / 用例 / 详情页 Fork 按钮 / 我的社区「我 Fork 的」段），下载功能取代 fork | 维护者 2026-12-02：fork 功能整合进「添加到书架」 |
| D17 | 社区里不再有「对自己」的特殊判断：自己的仓库与别人的完全同操作，自己的仓库也能收藏 | 维护者 2026-12-02：看自己的仓库和看别人的一样 |
| D18 | 详情页只保留一个动作：「添加到书架」/ 已在书架时显示「已添加到书架」（禁用）；推送入口只留在卡片集详情页 | 维护者 2026-12-02 |
| D19 | 判断「在书架上」= 该仓库的下载记录指向的本地卡片集仍存在；作者本人仓库也可用 source_deck_id 对应的本地卡片集判断 | 让作者看到自己的内容在书架时状态一致 |
| D20 | 删除卡片页的「我的社区」（书架 ↔ 我的社区 双页取消，/ 直接是书架），「我的社区」只留侧栏入口；底部第三个 Tab 与广场标题改名为「社区广场」 | 维护者 2026-12-02：直接删除卡片页面的我的社区，只留侧边栏的 |
| D21 | 卡片页恢复双页滑动，但两页是「书架 ↔ 收藏」：第 2 页收藏 = 我在社区广场 Star 过的仓库（只读列表，点进仓库详情），不是「我的社区」；「我的社区」仍只走侧栏 | 维护者 2026-12-02：将卡片页面分为「书架」和「收藏」两个部分，通过滑动切换 |
| D22 | 侧栏「我的社区」改名「我的仓库」（`/mine`），页面只展示我发布的仓库；「我 Star 的」段删除（收藏已在卡片页第 2 页） | 维护者 2026-12-02：“我的社区”改为“我的仓库”，里面只展示我的仓库 |

## 二、共享库 schema（已批准）

新建库文件 `community_mock.db`（三账号共用，与每人的 `cache_<user>.db` 物理隔离，本地库 schema 零改动），三张表见 §三，不建 PR 表。M1 先不建这个库，M2 做广场时一起落。

## 三、数据模型（共享库 `community_mock.db`）

### community_repos（仓库）

| 列 | 类型 | 说明 |
| --- | --- | --- |
| id | TEXT PK | 仓库 id |
| author_id / author_name | TEXT NOT NULL | 作者（登录名 / 展示名，本期=用户名） |
| title / description | TEXT NOT NULL | 标题 / 即 README（简介） |
| color / cover_path | TEXT | 卡片集颜色；封面在共享目录内的相对路径 |
| card_type / config | TEXT | 原样透传 `DeckImport.cardType` / `config` |
| card_count / content_hash | INT / TEXT | 快照卡片数、内容哈希（判断「本地有未推送改动」） |
| version | INTEGER NOT NULL DEFAULT 1 | 每次推送 +1，页面只显示「更新于」 |
| forked_from_repo_id / forked_from_version | TEXT / INT NULL | fork 来源；**D16 后停用**，列保留不删（不升 schemaVersion、不迁移） |
| source_deck_id | TEXT NULL | 作者本地卡片集 id（仅作者自己的库有意义） |
| created_at / updated_at | INTEGER NOT NULL | UTC 毫秒 |
| deleted_at | INTEGER NULL | 下架（软删） |

索引：`(deleted_at, created_at)`（广场倒序）、`(author_id, deleted_at)`（我的）；`(forked_from_repo_id)` 索引随 D16 停用但保留。

### community_repo_cards（仓库快照卡片）

| 列 | 类型 | 说明 |
| --- | --- | --- |
| id | TEXT PK | 快照行 id |
| repo_id | TEXT NOT NULL | 所属仓库 |
| sort_order | INTEGER NOT NULL | 顺序 |
| fields | TEXT NOT NULL | `CardFields` JSON（与现有模型零转换） |

索引：`(repo_id, sort_order)`。

### community_links（收藏 / 下载关系）

| 列 | 类型 | 说明 |
| --- | --- | --- |
| id | TEXT PK | |
| repo_id | TEXT NOT NULL | |
| user_id | TEXT NOT NULL | 登录用户名 |
| kind | TEXT NOT NULL | `star` / `download` |
| local_deck_id | TEXT NULL | 下载落到书架的卡片集 id（仅本机有意义） |
| created_at | INTEGER NOT NULL | |

唯一约束：`(repo_id, user_id, kind)`。计数口径：star 数 = kind=star 行数；下载数 = kind=download 行数（D16 后不再统计 fork 数）。

**不建 PR 表**（D5 搁置），避免死 schema。

## 四、与现有框架的复用点

| 社区动作 | 复用现有能力 |
| --- | --- |
| 下载到书架 | `ImportDeckUseCase` + `deck.source_key = repo.id`：首次建集，重复下载整条覆盖（`overwriteDeck` + `replaceCards`） |
| 发布 / 推送快照 | 读现有 `Deck` + `Card`，写共享库；封面复制到共享目录 |
| 卡片字段 | 直接复用 `CardFields` / `DeckImport` 的 JSON 形状，不新增 DTO |

## 五、验收链路

1. `community-test1` 登录 → 打开占位卡片集 → 加内容/改信息 → 发布为公开仓库。
2. 切到「社区」Tab（广场）→ 看到两个测试账号的仓库 → 点进详情 → star。
3. 「添加到书架」→ 书架出现同名卡片集，详情页按钮变「已添加到书架」（再点无效）。
4. 卡片页第 2 页「收藏」看 Star 过的仓库；侧栏「我的仓库」只看自己发布的仓库。
5. 反向验收：未发布卡片集在社区不可见；非作者推送被拒；自己的仓库也能收藏、也能添加到书架（不再有「对自己」的特殊限制）。

全程逐屏截图，按 AGENTS.md 交差四件套收尾。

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

### 待做

PR（D5 暂缓）；fork（D16 明确不做）；搜索正式实现；社区仓库下架 / 编辑简介；接后端时用 `HttpCommunityRepository` 替换 `LocalCommunityRepository`，页面与 provider 不动。
