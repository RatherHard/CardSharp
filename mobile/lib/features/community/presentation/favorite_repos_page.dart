import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_repo_list.dart';
import 'widgets/community_repo_row.dart';

/// 卡片页第二页「收藏」：我在社区广场 Star 过的仓库。
///
/// 只读列表：点击进仓库详情；收藏 / 取消收藏在详情页或广场里操作，
/// 这里刷新时跟随 `mineStarReposProvider`。
class FavoriteReposPage extends ConsumerWidget {
  const FavoriteReposPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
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
            child: CommunityRepoListShell(
              reposAsync: ref.watch(mineStarReposProvider),
              listKey: const ValueKey<String>('favorites_list'),
              emptyKey: const ValueKey<String>('favorites_empty'),
              errorKey: const ValueKey<String>('favorites_error'),
              retryKey: const ValueKey<String>('favorites_retry'),
              emptyTitle: AppStringsCommunity.communityFavoritesEmptyTitle,
              emptySubtitle: AppStringsCommunity.communityFavoritesEmptySubtitle,
              errorTitle: AppStringsCommunity.communityFavoritesFailed,
              onRetry: () => ref.invalidate(mineStarReposProvider),
              rowBuilder: (BuildContext context, CommunityRepo repo) =>
                  CommunityRepoRow(repo: repo, onTap: () => context.push<void>('/repo/${repo.id}')),
            ),
          ),
        ),
      ],
    );
  }
}
