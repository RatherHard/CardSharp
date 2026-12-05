import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/domain/community_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_community_repository.dart';

CommunityRepo _repo({String authorId = 'community-test1'}) {
  return CommunityRepo(
    id: 'repo-1',
    authorId: authorId,
    authorName: authorId,
    title: 'N2 核心词汇 · 环境篇',
    description: '环境话题的常见词汇。',
    color: '#10B981',
    cardCount: 3,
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

void main() {
  test('广场里收藏后，作者主页的数据同步显示已收藏', () async {
    final ProviderContainer container = _container(
      FakeCommunityRepository(repos: <CommunityRepo>[_repo()]),
    );
    await container.read(communityPlazaControllerProvider.future);

    await container.read(communityPlazaControllerProvider.notifier).toggleStar('repo-1');

    final List<CommunityRepo> authorRepos = await container.read(
      authorReposControllerProvider('community-test1').future,
    );
    expect(authorRepos.single.starredByMe, isTrue);
    expect(authorRepos.single.starCount, 1);
  });

  test('作者主页里取消收藏后，广场的数据同步取消', () async {
    final ProviderContainer container = _container(
      FakeCommunityRepository(repos: <CommunityRepo>[_repo()]),
    );
    await container.read(communityPlazaControllerProvider.future);
    await container.read(communityPlazaControllerProvider.notifier).toggleStar('repo-1');

    await container
        .read(authorReposControllerProvider('community-test1').notifier)
        .toggleStar('repo-1');

    final List<CommunityRepo> plaza = (await container.read(
      communityPlazaControllerProvider.future,
    )).repos;
    expect(plaza.single.starredByMe, isFalse);
    expect(plaza.single.starCount, 0);
  });
  test('作者页取消收藏后，仓库详情的收藏状态同步为未收藏', () async {
    final ProviderContainer container = _container(
      FakeCommunityRepository(repos: <CommunityRepo>[_repo()]),
    );
    await container.read(communityPlazaControllerProvider.future);
    await container.read(communityPlazaControllerProvider.notifier).toggleStar('repo-1');

    await container
        .read(authorReposControllerProvider('community-test1').notifier)
        .toggleStar('repo-1');

    final CommunityViewerState viewer = await container.read(
      communityViewerStateProvider('repo-1').future,
    );
    expect(viewer.starred, isFalse);
  });

  test('用例层拒绝收藏自己的仓库', () async {
    final ProviderContainer container = _container(
      FakeCommunityRepository(repos: <CommunityRepo>[_repo()]),
    );

    expect(
      () => container.read(setRepoStarUseCaseProvider)(
        'repo-1',
        userId: 'community-test1',
        authorId: 'community-test1',
        starred: true,
      ),
      throwsA(isA<CommunityException>()),
    );
  });
  test('一处收藏后，覆盖态立刻可读（不再依赖失效重读）', () async {
    final ProviderContainer container = _container(
      FakeCommunityRepository(repos: <CommunityRepo>[_repo()]),
    );
    final List<CommunityRepo> plaza = (await container.read(
      communityPlazaControllerProvider.future,
    )).repos;

    await container.read(communityPlazaControllerProvider.notifier).toggleStar('repo-1');

    final Map<String, ({bool starred, int count})> overrides = container.read(
      communityStarControllerProvider,
    );
    expect(starViewOf(plaza.single, overrides).starred, isTrue);
    expect(starViewOf(plaza.single, overrides).count, 1);
  });

  test('收藏写入失败时覆盖态回滚', () async {
    final ProviderContainer container = _container(
      FakeCommunityRepository(repos: <CommunityRepo>[_repo()])..failStar = true,
    );
    await container.read(communityPlazaControllerProvider.future);

    await expectLater(
      container.read(communityPlazaControllerProvider.notifier).toggleStar('repo-1'),
      throwsA(isA<StateError>()),
    );

    expect(container.read(communityStarControllerProvider), isEmpty);
  });

  test('自己的仓库调用收藏不会产生覆盖态', () async {
    final ProviderContainer container = _container(
      FakeCommunityRepository(repos: <CommunityRepo>[_repo(authorId: 'test')]),
    );
    final CommunityRepo repo = (await container.read(communityPlazaControllerProvider.future))
        .repos
        .single;

    await container.read(communityStarControllerProvider.notifier).toggle(repo);

    expect(container.read(communityStarControllerProvider), isEmpty);
  });
}
