import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/my_repos_page.dart';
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

Future<void> _pumpMyRepos(WidgetTester tester, FakeCommunityRepository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        communityRepositoryProvider.overrideWithValue(repository),
        communityUserIdProvider.overrideWithValue('test'),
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
    expect(find.text('别人的仓库'), findsNothing);
  });

  testWidgets('没有发布过仓库时显示空态', (WidgetTester tester) async {
    await _pumpMyRepos(tester, FakeCommunityRepository());

    expect(find.byKey(const ValueKey<String>('my_repos_empty')), findsOneWidget);
    expect(find.text('还没有发布过仓库'), findsOneWidget);
  });
}
