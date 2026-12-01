import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/storage/app_database.dart';
import 'package:cardsharp/core/storage/storage_providers.dart';
import 'package:cardsharp/features/decks/application/deck_list_state.dart';
import 'package:cardsharp/features/decks/application/decks_controller.dart';
import 'package:cardsharp/features/decks/data/local_deck_repository.dart';
import 'package:cardsharp/features/decks/data/local_library_seed.dart';
import 'package:cardsharp/main.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 假登录态：测试里手动切换「当前是谁」。
class _SignedInUser extends Notifier<String?> {
  @override
  String? build() => 'test';

  void switchTo(String userId) => state = userId;
}

final NotifierProvider<_SignedInUser, String?> _signedInUserProvider =
    NotifierProvider<_SignedInUser, String?>(_SignedInUser.new);

/// 换账号 = 换本地库。这条链路横跨「登录态 → currentUserId → 本地库 → 仓储 →
/// 书架控制器」四层，任何一层没接上都会表现为「换账号后还是上一个账号的书架」。
void main() {
  test('换登录账号后书架自动切到新账号的本地库', () async {
    final AppDatabase defaultDb = AppDatabase(
      NativeDatabase.memory(),
      seed: localLibrarySeedFor('test'),
    );
    final AppDatabase communityDb = AppDatabase(
      NativeDatabase.memory(),
      seed: localLibrarySeedFor('community-test1'),
    );
    addTearDown(() async {
      await defaultDb.close();
      await communityDb.close();
    });

    final ProviderContainer container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWith((Ref ref) => ref.watch(_signedInUserProvider)),
        appDatabaseProvider.overrideWith((Ref ref) {
          final String? userId = ref.watch(currentUserIdProvider);
          if (userId == null) {
            return null;
          }
          return userId == 'test' ? defaultDb : communityDb;
        }),
        deckRepositoryProvider.overrideWith((Ref ref) {
          final AppDatabase? database = ref.watch(appDatabaseProvider);
          if (database == null) {
            throw StateError('未登录：本地库尚未打开');
          }
          return LocalDeckRepository(database);
        }),
      ],
    );
    addTearDown(container.dispose);

    final DeckListState first = await container.read(decksControllerProvider.future);
    expect(first.decks.single.title, '五十音 · 清音入门');

    container.read(_signedInUserProvider.notifier).switchTo('community-test1');

    final DeckListState second = await container.read(decksControllerProvider.future);
    expect(second.decks.single.title, 'N2 核心词汇 · 环境篇');
  });
}
