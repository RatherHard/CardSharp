import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_repo_card.dart';
import 'widgets/community_search_ball.dart';
import 'widgets/community_state_views.dart';

/// 社区广场（底部 Tab 3）：浏览所有公开仓库，进入详情做 star / 下载 / Fork。
///
/// 列表本身只管「展示 + 触底加载」，写操作都在详情页做（决策 §四：详情页是
/// 唯一操作入口）；这张网格只保留最轻的 star 快捷按钮。
class CommunityPlazaPage extends ConsumerWidget {
  const CommunityPlazaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CommunityRepoListState> plazaAsync = ref.watch(
      communityPlazaControllerProvider,
    );
    final String? userId = ref.watch(communityUserIdProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabCommunity), automaticallyImplyLeading: false),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: RefreshIndicator(
                  key: const ValueKey<String>('community_refresh'),
                  onRefresh: () => ref.read(communityPlazaControllerProvider.notifier).refresh(),
                  child: switch (plazaAsync) {
                    AsyncData<CommunityRepoListState>(:final CommunityRepoListState value) =>
                      value.repos.isEmpty
                          ? const _EmptyPlaza()
                          : _PlazaGrid(
                              state: value,
                              userId: userId,
                              onLoadMore: () =>
                                  ref.read(communityPlazaControllerProvider.notifier).loadMore(),
                              onToggleStar: (CommunityRepo repo) => _toggleStar(context, ref, repo),
                            ),
                    AsyncError<CommunityRepoListState>() => CommunityErrorState(
                      key: const ValueKey<String>('community_error'),
                      retryKey: const ValueKey<String>('community_retry'),
                      onRetry: () => ref.invalidate(communityPlazaControllerProvider),
                    ),
                    _ => const Center(child: CircularProgressIndicator()),
                  },
                ),
              ),
              Positioned.fill(
                child: CommunitySearchBall(
                  bounds: constraints.biggest,
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(AppStringsCommunity.communitySearchComingSoon)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleStar(BuildContext context, WidgetRef ref, CommunityRepo repo) async {
    try {
      await ref.read(communityPlazaControllerProvider.notifier).toggleStar(repo.id);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text(AppStringsCommunity.communityStarFailed)));
      }
    }
  }
}

class _PlazaGrid extends StatelessWidget {
  const _PlazaGrid({
    required this.state,
    required this.userId,
    required this.onLoadMore,
    required this.onToggleStar,
  });

  final CommunityRepoListState state;
  final String? userId;
  final VoidCallback onLoadMore;
  final ValueChanged<CommunityRepo> onToggleStar;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        // 触底前 200px 预取下一页；与书架列表同一套阈值。
        if (notification.metrics.axis == Axis.vertical &&
            notification.metrics.extentAfter < 200 &&
            state.hasMore &&
            !state.loadingMore) {
          onLoadMore();
        }
        return false;
      },
      child: GridView.builder(
        key: const ValueKey<String>('community_repo_list'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: state.repos.length,
        itemBuilder: (BuildContext context, int index) {
          final CommunityRepo repo = state.repos[index];
          return CommunityRepoCard(
            repo: repo,
            isOwn: repo.isOwnedBy(userId),
            onTap: () => context.push<void>('/repo/${repo.id}'),
            onToggleStar: () => onToggleStar(repo),
          );
        },
      ),
    );
  }
}

class _EmptyPlaza extends StatelessWidget {
  const _EmptyPlaza();

  @override
  Widget build(BuildContext context) {
    // 空态也要能下拉刷新，所以放进可滚动容器而不是纯 Center。
    return ListView(
      key: const ValueKey<String>('community_no_data'),
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: const CommunityEmptyState(
            title: AppStringsCommunity.communityEmptyTitle,
            subtitle: AppStringsCommunity.communityEmptySubtitle,
          ),
        ),
      ],
    );
  }
}
