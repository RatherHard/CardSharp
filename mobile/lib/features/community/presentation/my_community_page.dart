import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_repo_row.dart';
import 'widgets/community_state_views.dart';

/// 「我的社区」：我的仓库 / 我 Star 的 两段列表，左右滑动切换。
///
/// 两处入口共用同一份内容：卡片页左滑（[MyCommunityBody] 内嵌，不建 Scaffold）
/// 与侧栏「我的」（[MyCommunityPage] 独立路由）。
class MyCommunityPage extends StatelessWidget {
  const MyCommunityPage({super.key, this.asRoute = true});

  final bool asRoute;

  @override
  Widget build(BuildContext context) {
    if (asRoute) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStringsCommunity.communityMineTitle)),
        body: const MyCommunityBody(asRoute: true),
      );
    }
    return const MyCommunityBody(asRoute: false);
  }
}

/// 「我的社区」内容主体。
///
/// 内嵌（卡片页左滑）时不画标题栏和 TabBar：左右滑动在「我的仓库 / 我 Star 的」
/// 两段之间切换，回到书架靠外层左滑页。
class MyCommunityBody extends ConsumerWidget {
  const MyCommunityBody({super.key, this.asRoute = false});

  final bool asRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PageView(
      key: const ValueKey<String>('mine_segments'),
      children: <Widget>[
        KeyedSubtree(
          key: const ValueKey<String>('mine_tab_repos'),
          child: _RepoListTab(
            provider: mineOwnReposProvider,
            emptyTitle: AppStringsCommunity.communityMineEmptyOwn,
          ),
        ),
        KeyedSubtree(
          key: const ValueKey<String>('mine_tab_stars'),
          child: _RepoListTab(
            provider: mineStarReposProvider,
            emptyTitle: AppStringsCommunity.communityMineEmptyStars,
          ),
        ),
      ],
    );
  }
}

class _RepoListTab extends ConsumerWidget {
  const _RepoListTab({required this.provider, required this.emptyTitle});

  final FutureProvider<List<CommunityRepo>> provider;
  final String emptyTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CommunityRepo>> reposAsync = ref.watch(provider);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(provider),
      child: reposAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => ListView(
          children: <Widget>[
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.5,
              child: CommunityErrorState(
                key: const ValueKey<String>('mine_error'),
                retryKey: const ValueKey<String>('mine_retry'),
                title: AppStringsCommunity.communityMineFailed,
                onRetry: () => ref.invalidate(provider),
              ),
            ),
          ],
        ),
        data: (List<CommunityRepo> repos) => repos.isEmpty
            ? ListView(
                children: <Widget>[
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.5,
                    child: CommunityEmptyState(
                      key: const ValueKey<String>('mine_empty'),
                      title: emptyTitle,
                      subtitle: AppStringsCommunity.communityMineEmptySubtitle,
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: repos.length,
                separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 8),
                itemBuilder: (BuildContext context, int index) => CommunityRepoRow(
                  repo: repos[index],
                  onTap: () => context.push<void>('/repo/${repos[index].id}'),
                ),
              ),
      ),
    );
  }
}
