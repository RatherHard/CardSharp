import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/my_community_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_community_repository.dart';

CommunityRepo _repo({required String id, required String title, String authorId = 'test'}) {
  return CommunityRepo(
    id: id,
    authorId: authorId,
    authorName: authorId,
    title: title,
    description: '',
    color: '#10B981',
    cardCount: 3,
    version: 1,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );
}

Future<void> _pumpMine(WidgetTester tester, FakeCommunityRepository repository) async {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      communityRepositoryProvider.overrideWithValue(repository),
      communityUserIdProvider.overrideWithValue('test'),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: MyCommunityBody(asRoute: true))),
    ),
  );
  await tester.pumpAndSettle();
}

/// 「我的社区」内容页是横向 PageView：左滑切到下一段。
Future<void> _swipeNext(WidgetTester tester) async {
  await tester.fling(
    find.byKey(const ValueKey<String>('mine_segments')),
    const Offset(-600, 0),
    1200,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('我的社区两段分别展示我的仓库 / 我 Star 的，滑动切换', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[
        _repo(id: 'repo-own', title: '我发布的仓库'),
        _repo(id: 'repo-star', title: '我收藏的仓库', authorId: 'community-test2'),
      ],
    );
    await repository.setStar('repo-star', userId: 'test', starred: true);
    await _pumpMine(tester, repository);

    // 默认第一段：我发布的仓库；别人的仓库不在这里。
    expect(find.byKey(const ValueKey<String>('mine_tab_repos')), findsOneWidget);
    expect(find.text('我发布的仓库'), findsOneWidget);
    expect(find.text('我收藏的仓库'), findsNothing);

    // 左滑切到「我 Star 的」，且顶部不再有标题栏 / TabBar。
    await _swipeNext(tester);
    expect(find.byKey(const ValueKey<String>('mine_tab_stars')), findsOneWidget);
    expect(find.text('我收藏的仓库'), findsOneWidget);
    expect(find.text('我的社区'), findsNothing);
  });

  testWidgets('两段为空时各自显示空态', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository();
    await _pumpMine(tester, repository);

    expect(find.text('还没有发布过仓库'), findsOneWidget);

    await _swipeNext(tester);
    expect(find.text('还没有 Star 过仓库'), findsOneWidget);
  });
}
