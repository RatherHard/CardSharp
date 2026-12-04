import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/repository_providers.dart';
import 'core/di/service_providers.dart';
import 'core/storage/app_database.dart';
import 'core/storage/storage_providers.dart';
import 'features/auth/application/auth_controller.dart';
import 'features/auth/data/auth_storage.dart';
import 'features/auth/data/fake_auth_repository.dart';
import 'features/auth/domain/auth_state.dart';
import 'features/cards/data/local_card_repository.dart';
import 'features/community/data/community_database.dart';
import 'features/community/data/local_community_repository.dart';
import 'features/decks/data/asset_bundled_deck_loader.dart';
import 'features/decks/data/file_deck_cover_service.dart';
import 'features/decks/data/local_deck_repository.dart';
import 'features/decks/data/local_library_seed.dart';
import 'features/decks/data/system_import_file_picker.dart';
import 'features/folders/data/local_folder_repository.dart';

/// 当前会话的本地库：按登录用户分库（换账号 = 换一个文件）。
///
/// 由登录态推导出的 `currentUserIdProvider` 驱动：
/// - 未登录 → null（此时停在登录页，没有页面会读本地库）；
/// - 换账号 → 用户 id 变化 → 旧库在 `onDispose` 里关闭、新库打开，
///   下游仓储 / 用例 / 控制器跟着重建，书架自动换成新账号的数据。
final Provider<AppDatabase?> appDatabaseProvider = Provider<AppDatabase?>((Ref ref) {
  final String? userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    return null;
  }
  // 用 `driftDatabase` 而不是自己 `NativeDatabase(File)`：后者在安卓上会直接
  // 打开系统 `libsqlite3.so`，部分机型被限制（表现为「卡片集加载失败」）；
  // `driftDatabase` 走 `sqlite3_flutter_libs` 提供的原生库。
  final AppDatabase database = AppDatabase(
    driftDatabase(name: databaseFileNameFor(userId)),
    seed: localLibrarySeedFor(userId),
  );
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

/// 社区共享库：所有账号共用一份 `community_mock.db`（决策 D15）。
///
/// 与 `appDatabaseProvider` 的关键差别：它**不随登录用户开关**。共享库只在应用
/// 启动时打开一次，登录 / 换账号都不会重建——否则「A 发布的仓库 B 看不到」，
/// 社区就演不出来了。应用退出时统一关闭。
final Provider<CommunityDatabase> communityDatabaseProvider = Provider<CommunityDatabase>((
  Ref ref,
) {
  final CommunityDatabase database = CommunityDatabase(driftDatabase(name: 'community_mock.db'));
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

/// 组合根（composition root）：全仓库唯一一处把 domain 端口接到具体实现的地方。
///
/// 约定（`AGENTS.md` §2.1）：
/// - application 层只依赖 `core/di/repository_providers.dart` 里的端口；
/// - 实现类（`Local*` / `Fake*` / 将来的 `Http*`）只允许出现在这里；
/// - 接后端时改这里的 override 即可，业务代码零改动。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository(const SecureAuthStorage())),
        // 当前用户由登录态推导（core 不能反向依赖 auth，所以覆盖写在组合根）。
        // 登录 / 退出登录都会改这里，本地库与仓储随之整体切换。
        currentUserIdProvider.overrideWith((Ref ref) {
          final AuthState? auth = ref.watch(authControllerProvider).value;
          return auth is AuthAuthenticated ? auth.user.id : null;
        }),
        cardRepositoryProvider.overrideWith((Ref ref) {
          final AppDatabase? database = ref.watch(appDatabaseProvider);
          if (database == null) {
            throw StateError('未登录：本地库尚未打开');
          }
          return LocalCardRepository(database);
        }),
        deckRepositoryProvider.overrideWith((Ref ref) {
          final AppDatabase? database = ref.watch(appDatabaseProvider);
          if (database == null) {
            throw StateError('未登录：本地库尚未打开');
          }
          return LocalDeckRepository(database);
        }),
        // 社区仓储：跨账号共享库，不依赖登录态（广场在登录后才会被访问）。
        communityRepositoryProvider.overrideWith(
          (Ref ref) => LocalCommunityRepository(ref.watch(communityDatabaseProvider)),
        ),
        // 文件夹与卡片集同一个本地库：删除文件夹要就近改 `decks.folder_id`，
        // 两者放一个库才能在同一个事务里完成（见 `LocalFolderRepository`）。
        folderRepositoryProvider.overrideWith((Ref ref) {
          final AppDatabase? database = ref.watch(appDatabaseProvider);
          if (database == null) {
            throw StateError('未登录：本地库尚未打开');
          }
          return LocalFolderRepository(database);
        }),
        // 本机能力：系统文件选择器、内置示例 asset、封面图存储。
        // 三者都是端口，实现类只允许出现在这个组合根里。
        importFilePickerProvider.overrideWithValue(const SystemImportFilePicker()),
        bundledDeckLoaderProvider.overrideWithValue(const AssetBundledDeckLoader()),
        deckCoverServiceProvider.overrideWithValue(FileDeckCoverService()),
      ],
      child: const CardSharpApp(),
    ),
  );
}
