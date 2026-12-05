import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/l10n/app_strings.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/community_plaza_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

Future<ProviderContainer> _pumpPlaza(
  WidgetTester tester,
  FakeCommunityRepository repository, {
  String? userId = 'test',
}) async {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      communityRepositoryProvider.overrideWithValue(repository),
      communityUserIdProvider.overrideWithValue(userId),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: CommunityPlazaPage()),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('广场以列表列出仓库：标题、简介、作者/卡数、社交计数', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[
        _repo(),
        _repo(id: 'repo-2', authorId: 'community-test2', title: 'N2 核心词汇 · 职场篇'),
      ],
      cards: <String, List<CardFields>>{
        'repo-1': <CardFields>[const CardFields(plaintext: '環境', ciphertext: 'かんきょう')],
      },
    );
    await _pumpPlaza(tester, repository);

    expect(find.byKey(const ValueKey<String>('community_repo_list')), findsOneWidget);
    expect(find.text('N2 核心词汇 · 环境篇'), findsOneWidget);
    expect(find.text('N2 核心词汇 · 职场篇'), findsOneWidget);
    expect(find.text('环境话题的常见词汇。'), findsNWidgets(2));
    // 作者名与卡片数拆成两段（作者名单独可点），所以分别断言。
    expect(find.text('community-test1'), findsOneWidget);
    expect(find.text(AppStringsCommunity.communityAuthorCountInline(3)), findsNWidgets(2));
    expect(find.text('收藏 0 · 下载 0'), findsNWidgets(2));
    expect(find.byKey(const ValueKey<String>('community_repo_repo-1')), findsOneWidget);
  });

  testWidgets('点收藏按钮后计数 +1，再点取消', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
    );
    await _pumpPlaza(tester, repository);

    await tester.tap(find.byKey(const ValueKey<String>('community_star_button_repo-1')));
    await tester.pumpAndSettle();
    expect(find.text('收藏 1 · 下载 0'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('community_star_button_repo-1')));
    await tester.pumpAndSettle();
    expect(find.text('收藏 0 · 下载 0'), findsOneWidget);
  });

  testWidgets('自己的仓库不显示收藏按钮', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(authorId: 'test')],
    );
    await _pumpPlaza(tester, repository);

    // 维护者 2026-12-05：自己的仓库不允许收藏，界面上直接不出现星标。
    expect(find.byKey(const ValueKey<String>('community_star_button_repo-1')), findsNothing);
    expect(find.text('收藏 0 · 下载 0'), findsOneWidget);
  });

  testWidgets('广场为空时显示空态', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository();
    await _pumpPlaza(tester, repository);

    expect(find.byKey(const ValueKey<String>('community_no_data')), findsOneWidget);
    expect(find.text('社区广场还没有仓库'), findsOneWidget);
  });

  testWidgets('搜索框按标题/作者过滤，清空后恢复', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[
        _repo(),
        _repo(id: 'repo-2', authorId: 'community-test2', title: 'N2 核心词汇 · 职场篇'),
      ],
    );
    await _pumpPlaza(tester, repository);

    await tester.enterText(find.byKey(const ValueKey<String>('community_search_field')), '职场');
    await tester.pumpAndSettle();
    expect(find.text('N2 核心词汇 · 职场篇'), findsOneWidget);
    expect(find.text('N2 核心词汇 · 环境篇'), findsNothing);

    // 作者命中：只出现在「作者」段，不再混进卡片集列表。
    await tester.enterText(
      find.byKey(const ValueKey<String>('community_search_field')),
      'community-test1',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('community_section_authors')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('community_author_hit_community-test1')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('community_repo_repo-1')), findsNothing);
    expect(find.byKey(const ValueKey<String>('community_repo_repo-2')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('community_search_clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('community_repo_repo-1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('community_repo_repo-2')), findsOneWidget);
  });

  testWidgets('搜索无结果时显示空态', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
    );
    await _pumpPlaza(tester, repository);

    await tester.enterText(find.byKey(const ValueKey<String>('community_search_field')), '不存在的关键词');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('community_search_no_result')), findsOneWidget);
    expect(find.text('没有找到匹配的仓库'), findsOneWidget);
  });

  testWidgets('加载失败显示错误态，点重试重新查询', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
    )..shouldFail = true;
    await _pumpPlaza(tester, repository);

    expect(find.byKey(const ValueKey<String>('community_error')), findsOneWidget);
    expect(find.text('社区广场加载失败'), findsOneWidget);
    expect(repository.fetchCalls, 1);

    repository.shouldFail = false;
    await tester.tap(find.byKey(const ValueKey<String>('community_retry')));
    await tester.pumpAndSettle();

    expect(repository.fetchCalls, 2);
    expect(find.text('N2 核心词汇 · 环境篇'), findsOneWidget);
  });
}
