import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/favorite_repos_page.dart';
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

Future<void> _pumpFavorites(
  WidgetTester tester,
  FakeCommunityRepository repository, {
  bool starRepo = false,
}) async {
  if (starRepo) {
    await repository.setStar('repo-star', userId: 'test', starred: true);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        communityRepositoryProvider.overrideWithValue(repository),
        communityUserIdProvider.overrideWithValue('test'),
      ],
      child: const MaterialApp(home: Scaffold(body: FavoriteReposPage())),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('收藏页列出我 Star 的仓库', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[
        _repo(id: 'repo-star', title: '我收藏的仓库', authorId: 'community-test2'),
        _repo(id: 'repo-other', title: '没收藏的仓库', authorId: 'community-test2'),
      ],
    );
    await _pumpFavorites(tester, repository, starRepo: true);

    expect(find.byKey(const ValueKey<String>('favorites_list')), findsOneWidget);
    expect(find.text('我收藏的仓库'), findsOneWidget);
    expect(find.text('没收藏的仓库'), findsNothing);
    expect(find.text('收藏'), findsOneWidget);
  });

  testWidgets('没有收藏时显示空态', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(id: 'repo-a', title: '别人的仓库')],
    );
    await _pumpFavorites(tester, repository);

    expect(find.byKey(const ValueKey<String>('favorites_empty')), findsOneWidget);
    expect(find.text('还没有收藏过仓库'), findsOneWidget);
  });
}
