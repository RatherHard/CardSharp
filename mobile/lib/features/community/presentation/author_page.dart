import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_repo_row.dart';
import 'widgets/community_state_views.dart';

/// 创作者主页（顶层全屏路由 `/author/:authorId`，不显示底部导航）。
///
/// 只做两件事：列出这个人发布过的仓库；行内可以直接收藏（乐观更新）。
/// 推送、添加到书架等动作仍然去仓库详情做（维护者 2026-12-05 决定）。
class AuthorPage extends ConsumerWidget {
  const AuthorPage({required this.authorId, this.authorName, super.key});

  /// 作者的登录名（稳定标识，认 id 不认名字）。
  final String authorId;

  /// 展示名，从上一页带过来；没带就从数据里取（避免加载时标题闪 id）。
  final String? authorName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CommunityRepo>> reposAsync = ref.watch(
      authorReposControllerProvider(authorId),
    );
    final Map<String, ({bool starred, int count})> overrides = ref.watch(
      communityStarControllerProvider,
    );
    final List<CommunityRepo>? repos = reposAsync.value == null
        ? null
        : <CommunityRepo>[
            for (final CommunityRepo repo in reposAsync.value!) applyStarOverride(repo, overrides),
          ];
    final String title =
        authorName ?? (repos != null && repos.isNotEmpty ? repos.first.authorName : authorId);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: switch (reposAsync) {
        // 注意用套过覆盖层的 repos，不要用 AsyncValue 里的原始列表。
        AsyncData<List<CommunityRepo>>() => _buildBody(
          context,
          ref,
          repos ?? const <CommunityRepo>[],
        ),
        AsyncError<List<CommunityRepo>>() => CommunityErrorState(
          key: const ValueKey<String>('author_error'),
          retryKey: const ValueKey<String>('author_retry'),
          title: AppStringsCommunity.communityAuthorLoadErrorTitle,
          onRetry: () => ref.invalidate(authorReposControllerProvider(authorId)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, List<CommunityRepo> repos) {
    final AuthorReposController controller = ref.read(
      authorReposControllerProvider(authorId).notifier,
    );
    return RefreshIndicator(
      key: const ValueKey<String>('author_refresh'),
      onRefresh: controller.refresh,
      child: repos.isEmpty
          // 空态也放进可滚动容器，保证能下拉刷新。
          ? ListView(
              key: const ValueKey<String>('author_no_repo'),
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                const SizedBox(
                  height: 420,
                  child: CommunityEmptyState(
                    title: AppStringsCommunity.communityAuthorEmptyTitle,
                    subtitle: AppStringsCommunity.communityAuthorEmptySubtitle,
                  ),
                ),
              ],
            )
          : ListView.separated(
              key: const ValueKey<String>('author_repo_list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              // 第一行是「已发布 N 个卡片集」，往下才是一行一个仓库。
              itemCount: repos.length + 1,
              separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10),
              itemBuilder: (BuildContext context, int index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                    child: Text(
                      AppStringsCommunity.communityAuthorRepoCount(repos.length),
                      key: const ValueKey<String>('author_repo_count'),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  );
                }
                final CommunityRepo repo = repos[index - 1];
                final bool isOwn = repo.isOwnedBy(ref.read(communityUserIdProvider));
                return CommunityRepoRow(
                  repo: repo,
                  rowKeyPrefix: 'author_repo',
                  onTap: () => context.push<void>('/repo/${repo.id}'),
                  // 自己的仓库不显示星标（维护者 2026-12-05）。
                  trailing: isOwn
                      ? null
                      : IconButton(
                          key: ValueKey<String>('author_star_${repo.id}'),
                          visualDensity: VisualDensity.compact,
                          tooltip: AppStringsCommunity.communityStarTooltip,
                          onPressed: () => _toggleStar(context, controller, repo.id),
                          icon: Icon(
                            repo.starredByMe ? Icons.star_rounded : Icons.star_border_rounded,
                            size: 22,
                            color: repo.starredByMe
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                );
              },
            ),
    );
  }

  Future<void> _toggleStar(
    BuildContext context,
    AuthorReposController controller,
    String repoId,
  ) async {
    try {
      await controller.toggleStar(repoId);
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStringsCommunity.communityStarFailed)));
    }
  }
}

/// 作者主页的路由地址：`/author/<id>?name=<展示名>`。
///
/// 名字只作展示用，通过查询参数带过去，避免页面加载时标题先闪一下 id。
String authorPathOf(CommunityRepo repo) => authorPath(repo.authorId, repo.authorName);

/// 同上，直接用 id + 展示名（搜索结果里的作者行只有这两样）。
String authorPath(String authorId, String authorName) =>
    '/author/$authorId?name=${Uri.encodeQueryComponent(authorName)}';
