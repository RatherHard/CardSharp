import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/features/cards/data/fake_card_repository.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/my_repos_page.dart';
import 'package:cardsharp/features/decks/data/fake_deck_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_community_repository.dart';

CommunityRepo _repo({
  required String id,
  required String title,
  String authorId = 'test',
  String? sourceDeckId,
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
    sourceDeckId: sourceDeckId,
  );
}

Future<void> _pumpMyRepos(
  WidgetTester tester,
  FakeCommunityRepository repository, {
  FakeDeckRepository? decks,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        communityRepositoryProvider.overrideWithValue(repository),
        communityUserIdProvider.overrideWithValue('test'),
        deckRepositoryProvider.overrideWithValue(decks ?? FakeDeckRepository()),
        cardRepositoryProvider.overrideWithValue(FakeCardRepository()),
      ],
      child: const MaterialApp(home: MyReposPage()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('只展示我发布的仓库，不展示别人的', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[
        _repo(id: 'repo-own', title: '我发布的仓库'),
        _repo(id: 'repo-other', title: '别人的仓库', authorId: 'community-test2'),
      ],
    );
    await _pumpMyRepos(tester, repository);

    expect(find.text('我的仓库'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('my_repos_list')), findsOneWidget);
    expect(find.text('我发布的仓库'), findsOneWidget);
    // 状态行与卡片集详情同口径：已上传到社区 · vN。
    expect(find.text('已上传到社区 · v1'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('repo_status_repo-own')), findsOneWidget);
    expect(find.text('别人的仓库'), findsNothing);
  });

  testWidgets('仓库还在但本地卡片集已删除时给出提示', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(id: 'repo-own', title: '我发布的仓库', sourceDeckId: 'missing-deck')],
    );
    await _pumpMyRepos(tester, repository);

    expect(find.text('本地卡片集已删除'), findsOneWidget);
  });

  testWidgets('没有发布过仓库时显示空态', (WidgetTester tester) async {
    await _pumpMyRepos(tester, FakeCommunityRepository());

    expect(find.byKey(const ValueKey<String>('my_repos_empty')), findsOneWidget);
    expect(find.text('还没有发布过仓库'), findsOneWidget);
  });
}
