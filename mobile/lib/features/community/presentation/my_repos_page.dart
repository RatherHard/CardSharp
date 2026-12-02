import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../decks/application/decks_controller.dart';
import '../../decks/domain/deck.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_repo_row.dart';
import 'widgets/community_state_views.dart';

/// 「我的仓库」：我发布到社区广场的仓库列表（侧栏入口，`/mine`）。
///
/// 我 Star 的仓库已挪到卡片页的「收藏」页，这里只展示自己发布的。
class MyReposPage extends ConsumerWidget {
  const MyReposPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CommunityRepo>> reposAsync = ref.watch(mineOwnReposProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStringsCommunity.communityMineTitle)),
      body: RefreshIndicator(
        key: const ValueKey<String>('my_repos_refresh'),
        onRefresh: () async => ref.invalidate(mineOwnReposProvider),
        child: reposAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace stackTrace) => ListView(
            children: <Widget>[
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: CommunityErrorState(
                  key: const ValueKey<String>('my_repos_error'),
                  retryKey: const ValueKey<String>('my_repos_retry'),
                  title: AppStringsCommunity.communityMineFailed,
                  onRetry: () => ref.invalidate(mineOwnReposProvider),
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
                        key: ValueKey<String>('my_repos_empty'),
                        title: AppStringsCommunity.communityMineEmptyOwn,
                        subtitle: AppStringsCommunity.communityMineEmptySubtitle,
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  key: const ValueKey<String>('my_repos_list'),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: repos.length,
                  separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int index) => _MyRepoRow(
                    repo: repos[index],
                    onTap: () => context.push<void>('/repo/${repos[index].id}'),
                  ),
                ),
        ),
      ),
    );
  }
}

/// 「我的仓库」的一行：在仓库行上补一条与卡片集详情同口径的社区状态。
class _MyRepoRow extends ConsumerWidget {
  const _MyRepoRow({required this.repo, required this.onTap});

  final CommunityRepo repo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String statusLine = _statusLine(ref);
    return CommunityRepoRow(repo: repo, onTap: onTap, statusLine: statusLine);
  }

  /// 我的仓库必然是已上传状态；顺带提示本地卡片集是否还在。
  String _statusLine(WidgetRef ref) {
    final String? sourceDeckId = repo.sourceDeckId;
    if (sourceDeckId == null) {
      return AppStringsCommunity.communityStatusPublished(repo.version);
    }
    final List<Deck>? decks = ref.watch(decksControllerProvider).value?.decks;
    // 书架还没加载完时先按「已上传」显示，避免闪一下「已删除」。
    if (decks != null && !decks.any((Deck deck) => deck.id == sourceDeckId)) {
      return AppStringsCommunity.communityStatusLocalDeckMissing;
    }
    return AppStringsCommunity.communityStatusPublished(repo.version);
  }
}
