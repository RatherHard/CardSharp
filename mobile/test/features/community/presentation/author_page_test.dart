import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/l10n/app_strings.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/author_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_community_repository.dart';

CommunityRepo _repo({
  String id = 'repo-1',
  String authorId = 'community-test1',
  String title = 'N2 核心词汇 · 环境篇',
  int cardCount = 3,
}) {
  return CommunityRepo(
    id: id,
    authorId: authorId,
    authorName: authorId,
    title: title,
    description: '环境话题的常见词汇。',
    color: '#10B981',
    cardCount: cardCount,
    version: 1,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );
}

ProviderContainer _container(FakeCommunityRepository repository) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      communityRepositoryProvider.overrideWithValue(repository),
      communityUserIdProvider.overrideWithValue('test'),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _pumpPage(
  WidgetTester tester,
  FakeCommunityRepository repository, {
  String authorId = 'community-test1',
  String? authorName = 'community-test1',
}) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _container(repository),
      child: MaterialApp(
        home: AuthorPage(authorId: authorId, authorName: authorName),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('作者主页只列这个人发布的仓库，并显示已发布数量', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[
        _repo(),
        _repo(id: 'repo-2', title: 'N2 核心词汇 · 职场篇'),
        _repo(id: 'repo-3', authorId: 'community-test2', title: '别人的仓库'),
      ],
    );
    await _pumpPage(tester, repository);

    expect(find.byKey(const ValueKey<String>('author_repo_list')), findsOneWidget);
    expect(find.text(AppStringsCommunity.communityAuthorRepoCount(2)), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('author_repo_repo-1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('author_repo_repo-2')), findsOneWidget);
    // 别人的仓库不出现在这个人的主页上。
    expect(find.byKey(const ValueKey<String>('author_repo_repo-3')), findsNothing);
  });

  testWidgets('行内点星标即收藏，计数立刻 +1', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
    );
    await _pumpPage(tester, repository);

    expect(find.text('收藏 0 · 下载 0'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('author_star_repo-1')));
    await tester.pumpAndSettle();

    expect(find.text('收藏 1 · 下载 0'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('作者没发布过仓库时显示空态', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(authorId: 'community-test2')],
    );
    await _pumpPage(tester, repository);

    expect(find.byKey(const ValueKey<String>('author_no_repo')), findsOneWidget);
    expect(find.text(AppStringsCommunity.communityAuthorEmptyTitle), findsOneWidget);
  });

  testWidgets('加载失败显示错误态，重试后恢复列表', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
    )..shouldFail = true;
    await _pumpPage(tester, repository);

    expect(find.byKey(const ValueKey<String>('author_error')), findsOneWidget);

    repository.shouldFail = false;
    await tester.tap(find.byKey(const ValueKey<String>('author_retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('author_repo_repo-1')), findsOneWidget);
  });

  testWidgets('点一行仓库进入仓库详情', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
    );
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final GoRouter router = GoRouter(
      initialLocation: '/author/community-test1?name=community-test1',
      routes: <RouteBase>[
        GoRoute(
          path: '/author/:authorId',
          builder: (_, GoRouterState state) => AuthorPage(
            authorId: state.pathParameters['authorId']!,
            authorName: state.uri.queryParameters['name'],
          ),
        ),
        GoRoute(
          path: '/repo/:repoId',
          builder: (_, GoRouterState state) =>
              Scaffold(body: Text('repo-detail-${state.pathParameters['repoId']}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: _container(repository),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('author_repo_repo-1')));
    await tester.pumpAndSettle();

    expect(find.text('repo-detail-repo-1'), findsOneWidget);
  });
}
