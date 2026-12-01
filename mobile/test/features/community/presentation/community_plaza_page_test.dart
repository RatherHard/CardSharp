import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/network/page.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/domain/community_repository.dart';
import 'package:cardsharp/features/community/presentation/community_plaza_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeCommunityRepository implements CommunityRepository {
  _FakeCommunityRepository(this.repos);

  final List<CommunityRepo> repos;

  /// 置 true 后下一次查询抛错，用来验证错误态与重试。
  bool shouldFail = false;
  int calls = 0;

  @override
  Future<PagedResult<CommunityRepo>> fetchRepos({String? cursor, int limit = 20}) async {
    calls++;
    if (shouldFail) {
      throw StateError('社区共享库打开失败');
    }
    return PagedResult<CommunityRepo>(items: repos, nextCursor: null);
  }
}

CommunityRepo _repo({
  String id = 'repo-1',
  String title = 'N2 核心词汇 · 环境篇',
  String description = '环境话题的常见词汇。',
  int stars = 2,
  int downloads = 1,
  int forks = 0,
  int cardCount = 3,
}) {
  return CommunityRepo(
    id: id,
    authorId: 'community-test1',
    authorName: 'community-test1',
    title: title,
    description: description,
    color: '#10B981',
    cardCount: cardCount,
    version: 1,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
    starCount: stars,
    downloadCount: downloads,
    forkCount: forks,
  );
}

Future<ProviderContainer> _pumpPlaza(
  WidgetTester tester,
  _FakeCommunityRepository repository,
) async {
  final ProviderContainer container = ProviderContainer(
    overrides: [communityRepositoryProvider.overrideWithValue(repository)],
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
  testWidgets('广场列出仓库：标题、简介、作者/卡数、社交计数', (WidgetTester tester) async {
    final _FakeCommunityRepository repository = _FakeCommunityRepository(<CommunityRepo>[
      _repo(),
      _repo(id: 'repo-2', title: 'N2 核心词汇 · 职场篇', stars: 5, downloads: 3, forks: 1),
    ]);
    await _pumpPlaza(tester, repository);

    expect(find.byKey(const ValueKey<String>('community_repo_list')), findsOneWidget);
    expect(find.text('N2 核心词汇 · 环境篇'), findsOneWidget);
    expect(find.text('N2 核心词汇 · 职场篇'), findsOneWidget);
    expect(find.text('community-test1 · 3 张卡片'), findsNWidgets(2));
    expect(find.text('收藏 2 · 下载 1 · Fork 0'), findsOneWidget);
    expect(find.text('收藏 5 · 下载 3 · Fork 1'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('community_repo_repo-1')), findsOneWidget);
  });

  testWidgets('仓库没有简介时显示占位文案', (WidgetTester tester) async {
    await _pumpPlaza(tester, _FakeCommunityRepository(<CommunityRepo>[_repo(description: '')]));

    expect(find.text('这个仓库还没有简介'), findsOneWidget);
  });

  testWidgets('广场为空时显示空态', (WidgetTester tester) async {
    await _pumpPlaza(tester, _FakeCommunityRepository(const <CommunityRepo>[]));

    expect(find.byKey(const ValueKey<String>('community_no_data')), findsOneWidget);
    expect(find.text('社区还没有仓库'), findsOneWidget);
  });

  testWidgets('加载失败显示错误态，点重试重新查询', (WidgetTester tester) async {
    final _FakeCommunityRepository repository = _FakeCommunityRepository(<CommunityRepo>[_repo()])
      ..shouldFail = true;
    await _pumpPlaza(tester, repository);

    expect(find.byKey(const ValueKey<String>('community_error')), findsOneWidget);
    expect(find.text('社区加载失败'), findsOneWidget);
    expect(repository.calls, 1);

    repository.shouldFail = false;
    await tester.tap(find.byKey(const ValueKey<String>('community_retry')));
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.text('N2 核心词汇 · 环境篇'), findsOneWidget);
  });
}
