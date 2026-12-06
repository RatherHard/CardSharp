# AGENTS.md

> **CardSharp（卡锐思）**：可拓展的 AI 卡片助手，把资料变成可运行的卡片集合，用长期学习计划驱动持续记忆。本文件是代理的唯一入口；规则直接照表执行，细节才去翻文档。

## 文档

| 文件 | 管什么 |
| --- | --- |
| [需求](docs/01-需求.md) | 做什么：E1–E8 功能、验收、指标 |
| [设计](docs/02-设计.md) | 怎么做：架构、数据模型、接口、页面口径（§10）、界面 tokens（§11） |
| [工程规范](docs/03-工程规范.md) | 细则：目录/DI/命名/错误/测试用例要求/钩子机制/环境坑 |

**冲突优先级**：需求 > 设计 > 本文件 > 工程规范 > 代码现状；文档冲突时停下来问人类，不要自己选。

## 规则表（先读表，再干活）

| 规则 | 由什么拦住 |
| --- | --- |
| 分层 `presentation → application → domain ← data`；端口在 `core/di`，装配只在 `main.dart` | 评审按 import 查；违反直接打回 |
| 带 `fromJson`/`toJson` 的模型必须 `@freezed` + `@JsonSerializable(fieldRename: FieldRename.snake)`，标识符小驼峰 | `flutter analyze --fatal-infos` |
| 用户可见文案只在 `AppStrings`；`data/application/domain` 不写中文 | 同上 |
| 新增交互必须带 Key：`'<区域>_<组件>[_<动作>]'` | widget 测试按 Key 断言 |
| 写新函数/常量/规则前先搜现成；同一规则出现第二处就抽公共 | 评审 |
| 每次提交前四条门禁全绿，顺序不能换 | `dart format --set-exit-if-changed lib test` → `flutter analyze --fatal-infos` → `flutter test --coverage`（≥60%）→ `flutter build apk --debug`（涉及界面/插件）；CI 同一套 |
| 改注解模型后跑 `dart run build_runner build`，生成代码提交 | CI 比对 `git status --porcelain lib` |
| 禁止调试残留（`print`/`debugPrint`/`console.log`）、注释掉的大段代码、密钥入库 | 评审 + CI |
| 测试要能真失败：禁止 mock 顶替被测行为、禁止自证断言 | 评审（破坏功能后测试必须红） |
| 界面可见改动必须装到真机/模拟器点一遍并截图 | 交差自检：没截图路径不算完成 |
| 破坏性操作（删除/覆盖）必须二次确认并写明后果 | 评审 |
| Conventional Commits，中文正文，subject ≤50 字、无句号，一次一件事；禁止 `git add -A` | 评审 + 钩子 |
| 分支 `<type>/<kebab-case>` 从 `main` 切，`main` 只走 PR（CI 绿 + ≥1 review + 改了什么/为什么/怎么验证） | 分支保护 |
| 单文件 ≤20 KB（`*.g.dart`/`*.freezed.dart`/锁文件/资源/`*.md` 豁免） | `.githooks/pre-commit`，被拒就拆文件，禁止 `--no-verify` |

## 必须停下来问人类

- 需求与设计冲突，或文档没写清
- 新增第三方依赖（尤其大依赖）
- 改数据库 Schema（影响迁移）
- 改公开 API 契约 / JSON 字段形状
- 发现安全漏洞
- 任务范围超出 MVP（需求 §6）

## 本机环境（三条最容易踩的）

- GitHub HTTPS 被重置 → git 走 SSH（`~/.ssh/config` 已指向 `ssh.github.com:443`）。
- Flutter/pub 走国内镜像；`sqlite3` 原生库走 `pubspec.yaml` 的 `url_pattern` 镜像，能直连后可删。
- AGP 9.3.1 / Kotlin 2.4.20 / Gradle 9.5.0 / `compileSdk 37` 已固定，**不要降回**。

命令前缀：`$env:JAVA_HOME='E:\dev\jdk17'; $env:ANDROID_HOME='E:\dev\android-sdk'; $env:ANDROID_SDK_ROOT='E:\dev\android-sdk'; $env:PUB_HOSTED_URL='https://pub.flutter-io.cn'; $env:FLUTTER_STORAGE_BASE_URL='https://storage.flutter-io.cn'`

## 交差格式（界面改动必写）

**做了什么 / 测试命令与通过数 / 截图路径 / 没验证到的**；没截图路径 = 没做完。

## 工作流

读需求与设计确认验收 → 搜现有实现 → 复杂改动先写方案 → 小步实现（每步可跑）→ 补测试 → 自查 `git diff` 删调试残留 → 跑门禁 → 截图交差 → 提交（一功能一提交）。

**文档同步**：架构/数据模型/API 变 → 设计；取舍与被否方案 → 设计 §13；工程约定变 → 工程规范。需求变更只能由人类提，代理不得扩范围。
