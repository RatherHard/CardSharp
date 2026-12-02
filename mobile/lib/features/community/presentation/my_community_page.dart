import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_repo_row.dart';
import 'widgets/community_state_views.dart';

/// 「我的社区」：我的仓库 / 我 Star 的 两段列表（侧栏入口，`/mine`）。
class MyCommunityPage extends StatelessWidget {
  const MyCommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStringsCommunity.communityMineTitle)),
      body: const _MyCommunityBody(),
    );
  }
}

class _MyCommunityBody extends ConsumerWidget {
  const _MyCommunityBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    return DefaultTabController(
      length: 2,
      child: Column(
        children: <Widget>[
          Material(
            color: theme.colorScheme.surface,
            child: const TabBar(
              tabs: <Widget>[
                Tab(
                  key: ValueKey<String>('mine_tab_repos'),
                  text: AppStringsCommunity.communityMineTabOwn,
                ),
                Tab(
                  key: ValueKey<String>('mine_tab_stars'),
                  text: AppStringsCommunity.communityMineTabStars,
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: <Widget>[
                _RepoListTab(
                  provider: mineOwnReposProvider,
                  emptyTitle: AppStringsCommunity.communityMineEmptyOwn,
                ),
                _RepoListTab(
                  provider: mineStarReposProvider,
                  emptyTitle: AppStringsCommunity.communityMineEmptyStars,
                ),
              ],
            ),
          ),
        ],
      ),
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
