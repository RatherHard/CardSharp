import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/network/page.dart';
import '../../decks/presentation/widgets/deck_cover.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';

/// 社区广场（底部 Tab 3）。
///
/// 本轮范围（决策 M2）：列出共享库里的公开仓库，点进详情、star / 下载 / fork
/// 在 M3 补；所以这里点条目先给「即将上线」提示，不做半截跳转。
class CommunityPlazaPage extends ConsumerWidget {
  const CommunityPlazaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<PagedResult<CommunityRepo>> reposAsync = ref.watch(communityPlazaProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabCommunity), automaticallyImplyLeading: false),
      body: RefreshIndicator(
        key: const ValueKey<String>('community_refresh'),
        onRefresh: () async => ref.invalidate(communityPlazaProvider),
        child: switch (reposAsync) {
          AsyncData<PagedResult<CommunityRepo>>(:final PagedResult<CommunityRepo> value) =>
            value.items.isEmpty ? const _CommunityEmptyState() : _RepoList(repos: value.items),
          AsyncError<PagedResult<CommunityRepo>>() => _CommunityErrorState(
            onRetry: () => ref.invalidate(communityPlazaProvider),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _RepoList extends StatelessWidget {
  const _RepoList({required this.repos});

  final List<CommunityRepo> repos;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: const ValueKey<String>('community_repo_list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: repos.length,
      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 4),
      itemBuilder: (BuildContext context, int index) => _RepoRow(repo: repos[index]),
    );
  }
}

class _RepoRow extends StatelessWidget {
  const _RepoRow({required this.repo});

  final CommunityRepo repo;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color secondary = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      key: ValueKey<String>('community_repo_${repo.id}'),
      onTap: () =>
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text(AppStrings.communityDetailComingSoon))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(width: 72, height: 88, child: DeckCover(tint: deckTint(repo.color))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    repo.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    repo.description.isEmpty
                        ? AppStrings.communityRepoNoDescription
                        : repo.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: secondary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.communityRepoMeta(repo.authorName, repo.cardCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: secondary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.communityRepoStats(
                      repo.starCount,
                      repo.downloadCount,
                      repo.forkCount,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(color: secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityEmptyState extends StatelessWidget {
  const _CommunityEmptyState();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListView(
      key: const ValueKey<String>('community_no_data'),
      padding: const EdgeInsets.fromLTRB(32, 120, 32, 32),
      children: <Widget>[
        Text(
          AppStrings.communityEmptyTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.communityEmptySubtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _CommunityErrorState extends StatelessWidget {
  const _CommunityErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListView(
      key: const ValueKey<String>('community_error'),
      padding: const EdgeInsets.fromLTRB(32, 120, 32, 32),
      children: <Widget>[
        Text(
          AppStrings.communityLoadErrorTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            key: const ValueKey<String>('community_retry'),
            onPressed: onRetry,
            child: const Text(AppStrings.communityLoadErrorRetry),
          ),
        ),
      ],
    );
  }
}
