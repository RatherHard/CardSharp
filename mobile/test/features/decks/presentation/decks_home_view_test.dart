import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/theme/app_theme.dart';
import 'package:cardsharp/features/cards/data/fake_card_repository.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/decks/data/fake_deck_repository.dart';
import 'package:cardsharp/features/decks/presentation/decks_home_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../community/support/fake_community_repository.dart';

/// 卡片 Tab 的双页结构：书架 ↔ 我的社区，左滑切换、页码指示可点。
void main() {
  Future<FakeCommunityRepository> pumpHome(WidgetTester tester) async {
    final FakeCommunityRepository community = FakeCommunityRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deckRepositoryProvider.overrideWithValue(FakeDeckRepository()),
          cardRepositoryProvider.overrideWithValue(FakeCardRepository()),
          communityRepositoryProvider.overrideWithValue(community),
          communityUserIdProvider.overrideWithValue('test'),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: DecksHomeView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return community;
  }

  testWidgets('默认停在书架页', (WidgetTester tester) async {
    await pumpHome(tester);

    expect(find.byKey(const ValueKey<String>('decks_home_pager')), findsOneWidget);
    expect(find.text('搜索卡片集和卡片'), findsOneWidget);
    expect(find.text('我的社区'), findsNothing);
  });

  testWidgets('左滑进入我的社区，三段 Tab 出现', (WidgetTester tester) async {
    await pumpHome(tester);

    await tester.fling(
      find.byKey(const ValueKey<String>('decks_home_pager')),
      const Offset(-600, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('mine_tab_repos')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('mine_tab_stars')), findsOneWidget);
    // 标题栏保留，但返回箭头已删除：回书架靠外层左滑或底部页码点。
    expect(find.byKey(const ValueKey<String>('mine_back_to_shelf')), findsNothing);
    expect(find.byKey(const ValueKey<String>('mine_drawer_button')), findsOneWidget);
  });

  testWidgets('点「我的社区」页码点切回书架', (WidgetTester tester) async {
    await pumpHome(tester);

    await tester.fling(
      find.byKey(const ValueKey<String>('decks_home_pager')),
      const Offset(-600, 0),
      1200,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('mine_tab_repos')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('decks_pager_shelf')));
    await tester.pumpAndSettle();
    expect(find.text('搜索卡片集和卡片'), findsOneWidget);
  });
}
