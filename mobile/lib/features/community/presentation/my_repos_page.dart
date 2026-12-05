import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../decks/application/decks_controller.dart';
import '../../decks/domain/deck.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_repo_list.dart';
import 'author_page.dart';
import 'widgets/community_repo_row.dart';
import 'widgets/community_repo_status.dart';

/// 「我的仓库」：我发布到社区广场的仓库列表（侧栏入口，`/mine`）。
///
/// 我 Star 的仓库已挪到卡片页的「收藏」页，这里只展示自己发布的。
class MyReposPage extends ConsumerWidget {
  const MyReposPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStringsCommunity.communityMineTitle)),
      body: RefreshIndicator(
        key: const ValueKey<String>('my_repos_refresh'),
        onRefresh: () async => ref.invalidate(mineOwnReposProvider),
        child: CommunityRepoListShell(
          reposAsync: ref.watch(mineOwnReposProvider),
          listKey: const ValueKey<String>('my_repos_list'),
          emptyKey: const ValueKey<String>('my_repos_empty'),
          errorKey: const ValueKey<String>('my_repos_error'),
          retryKey: const ValueKey<String>('my_repos_retry'),
          emptyTitle: AppStringsCommunity.communityMineEmptyOwn,
          emptySubtitle: AppStringsCommunity.communityMineEmptySubtitle,
          errorTitle: AppStringsCommunity.communityMineFailed,
          onRetry: () => ref.invalidate(mineOwnReposProvider),
          listPadding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          rowBuilder: (BuildContext context, CommunityRepo repo) =>
              _MyRepoRow(repo: repo, onTap: () => context.push<void>('/repo/${repo.id}')),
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
    final List<Deck>? decks = ref.watch(decksControllerProvider).value?.decks;
    return CommunityRepoRow(
      repo: applyStarOverride(repo, ref.watch(communityStarControllerProvider)),
      onTap: onTap,
      // 自己的仓库也能点作者名进自己的主页（维护者 2026-12-05：入口四处一致）。
      onTapAuthor: () => context.push<void>(authorPathOf(repo)),
      statusLine: communityRepoStatusText(repo: repo, decks: decks),
    );
  }
}
