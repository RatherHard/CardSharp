import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/my_community_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_community_repository.dart';

CommunityRepo _repo({
  required String id,
  required String title,
  String authorId = 'test',
  String? forkedFromRepoId,
}) {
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
    forkedFromRepoId: forkedFromRepoId,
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

void main() {
  testWidgets('我的社区三段分别展示原创 / fork / 收藏', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[
        _repo(id: 'repo-own', title: '我发布的仓库'),
        _repo(id: 'repo-fork', title: '我从别人那 fork 的', forkedFromRepoId: 'repo-x'),
        _repo(id: 'repo-star', title: '我收藏的仓库', authorId: 'community-test2'),
      ],
    );
    await repository.setStar('repo-star', userId: 'test', starred: true);
    await _pumpMine(tester, repository);

    // 默认第一段：原创仓库（不含 fork 副本）。
    expect(find.text('我发布的仓库'), findsOneWidget);
    expect(find.text('我从别人那 fork 的'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('mine_tab_forks')));
    await tester.pumpAndSettle();
    expect(find.text('我从别人那 fork 的'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('mine_tab_stars')));
    await tester.pumpAndSettle();
    expect(find.text('我收藏的仓库'), findsOneWidget);
  });

  testWidgets('三段为空时各自显示空态', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository();
    await _pumpMine(tester, repository);

    expect(find.text('还没有发布过仓库'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('mine_tab_forks')));
    await tester.pumpAndSettle();
    expect(find.text('还没有 Fork 过仓库'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('mine_tab_stars')));
    await tester.pumpAndSettle();
    expect(find.text('还没有 Star 过仓库'), findsOneWidget);
  });
}
