import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_repo_row.dart';
import 'widgets/community_state_views.dart';

/// 卡片页第二页「收藏」：我在社区广场 Star 过的仓库。
///
/// 只读列表：点击进仓库详情；收藏 / 取消收藏在详情页或广场里操作，
/// 这里刷新时跟随 `mineStarReposProvider`。
class FavoriteReposPage extends ConsumerWidget {
  const FavoriteReposPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<CommunityRepo>> reposAsync = ref.watch(mineStarReposProvider);
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  AppStringsCommunity.communityFavoritesTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                key: const ValueKey<String>('favorites_drawer_button'),
                tooltip: AppStringsCommunity.communityMineMenuTooltip,
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            key: const ValueKey<String>('favorites_refresh'),
            onRefresh: () async => ref.invalidate(mineStarReposProvider),
            child: reposAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (Object error, StackTrace stackTrace) => ListView(
                children: <Widget>[
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.5,
                    child: CommunityErrorState(
                      key: const ValueKey<String>('favorites_error'),
                      retryKey: const ValueKey<String>('favorites_retry'),
                      title: AppStringsCommunity.communityFavoritesFailed,
                      onRetry: () => ref.invalidate(mineStarReposProvider),
                    ),
                  ),
                ],
              ),
              data: (List<CommunityRepo> repos) => repos.isEmpty
                  ? ListView(
                      children: <Widget>[
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.5,
                          child: const CommunityEmptyState(
                            key: ValueKey<String>('favorites_empty'),
                            title: AppStringsCommunity.communityFavoritesEmptyTitle,
                            subtitle: AppStringsCommunity.communityFavoritesEmptySubtitle,
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      key: const ValueKey<String>('favorites_list'),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: repos.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (BuildContext context, int index) => CommunityRepoRow(
                        repo: repos[index],
                        onTap: () => context.push<void>('/repo/${repos[index].id}'),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
