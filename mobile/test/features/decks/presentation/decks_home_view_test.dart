import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/l10n/app_strings.dart';
import 'package:cardsharp/core/theme/app_theme.dart';
import 'package:cardsharp/features/cards/data/fake_card_repository.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/decks/data/fake_deck_repository.dart';
import 'package:cardsharp/features/decks/presentation/decks_home_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../community/support/fake_community_repository.dart';

/// 卡片 Tab 的双页结构：书架 ↔ 收藏，左滑切换、页码指示可点。
void main() {
  Future<FakeCommunityRepository> pumpHome(
    WidgetTester tester, {
    FakeCommunityRepository? community,
  }) async {
    final FakeCommunityRepository repository = community ?? FakeCommunityRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deckRepositoryProvider.overrideWithValue(FakeDeckRepository()),
          cardRepositoryProvider.overrideWithValue(FakeCardRepository()),
          communityRepositoryProvider.overrideWithValue(repository),
          communityUserIdProvider.overrideWithValue('test'),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: DecksHomeView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  CommunityRepo starredRepo() {
    return CommunityRepo(
      id: 'repo-star',
      authorId: 'community-test2',
      authorName: 'community-test2',
      title: '我收藏的仓库',
      description: '',
      color: '#10B981',
      cardCount: 3,
      version: 1,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
    );
  }

  testWidgets('默认停在书架页', (WidgetTester tester) async {
    await pumpHome(tester);

    expect(find.byKey(const ValueKey<String>('decks_home_pager')), findsOneWidget);
    expect(find.text(AppStrings.searchHint), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('favorites_list')), findsNothing);
  });

  testWidgets('左滑进入收藏页，展示我 Star 的仓库', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[starredRepo()],
    );
    await repository.setStar('repo-star', userId: 'test', starred: true);
    await pumpHome(tester, community: repository);

    await tester.fling(
      find.byKey(const ValueKey<String>('decks_home_pager')),
      const Offset(-600, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('favorites_list')), findsOneWidget);
    expect(find.text('我收藏的仓库'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('favorites_drawer_button')), findsOneWidget);
  });

  testWidgets('收藏页为空时显示空态', (WidgetTester tester) async {
    await pumpHome(tester);

    await tester.fling(
      find.byKey(const ValueKey<String>('decks_home_pager')),
      const Offset(-600, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('favorites_empty')), findsOneWidget);
    expect(find.text('还没有收藏过仓库'), findsOneWidget);
  });

  testWidgets('点「收藏」页码点切回书架', (WidgetTester tester) async {
    await pumpHome(tester);

    await tester.tap(find.byKey(const ValueKey<String>('decks_pager_favorites')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('favorites_empty')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('decks_pager_shelf')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.searchHint), findsOneWidget);
  });
}
