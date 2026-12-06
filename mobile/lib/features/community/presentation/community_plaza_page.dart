import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'author_page.dart';
import 'widgets/community_plaza_row.dart';
import 'widgets/community_state_views.dart';

/// 社区广场（底部 Tab 3）：浏览所有公开仓库，进入详情后 star / 添加到书架。
///
/// 列表本身只管「展示 + 触底加载」；行内只保留最轻的 star 快捷按钮。
///
/// 顶部搜索框先按「已加载仓库」做本地过滤（标题 / 简介 / 作者），真正的全量
/// 搜索等接入后端后再换掉。
class CommunityPlazaPage extends ConsumerStatefulWidget {
  const CommunityPlazaPage({super.key});

  @override
  ConsumerState<CommunityPlazaPage> createState() => _CommunityPlazaPageState();
}

class _CommunityPlazaPageState extends ConsumerState<CommunityPlazaPage> {
  final TextEditingController _searchController = TextEditingController();
  String _keyword = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<CommunityRepoListState> plazaAsync = ref.watch(
      communityPlazaControllerProvider,
    );
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabCommunity), automaticallyImplyLeading: false),
      body: Column(
        children: <Widget>[
          _PlazaSearchBar(
            controller: _searchController,
            hasKeyword: _keyword.isNotEmpty,
            onKeywordChanged: (String value) => setState(() => _keyword = value.trim()),
            onClearKeyword: () {
              _searchController.clear();
              setState(() => _keyword = '');
            },
          ),
          Expanded(
            child: RefreshIndicator(
              key: const ValueKey<String>('community_refresh'),
              onRefresh: () => ref.read(communityPlazaControllerProvider.notifier).refresh(),
              child: switch (plazaAsync) {
                AsyncData<CommunityRepoListState>(:final CommunityRepoListState value) =>
                  _buildList(value),
                AsyncError<CommunityRepoListState>() => CommunityErrorState(
                  key: const ValueKey<String>('community_error'),
                  retryKey: const ValueKey<String>('community_retry'),
                  onRetry: () => ref.invalidate(communityPlazaControllerProvider),
                ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(CommunityRepoListState state) {
    // 收藏状态读共享覆盖层：一处点星标，所有页面同帧变（不再失效重读）。
    final Map<String, ({bool starred, int count})> overrides = ref.watch(
      communityStarControllerProvider,
    );
    if (_keyword.isEmpty) {
      return state.repos.isEmpty
          ? const _EmptyPlaza()
          : _PlazaList(
              viewerId: ref.watch(communityUserIdProvider),
              repos: <CommunityRepo>[
                for (final CommunityRepo repo in state.repos) applyStarOverride(repo, overrides),
              ],
              hasMore: state.hasMore,
              loadingMore: state.loadingMore,
              onLoadMore: () => ref.read(communityPlazaControllerProvider.notifier).loadMore(),
              onToggleStar: (CommunityRepo repo) => _toggleStar(repo),
            );
    }
    // 关键词搜索：作者与卡片集分开列，和首页搜索的「文件夹 / 卡片集 / 卡片」分区一致。
    final List<CommunityRepo> repoHits = <CommunityRepo>[
      for (final CommunityRepo repo in _repoFilter(state.repos)) applyStarOverride(repo, overrides),
    ];
    final List<CommunityRepo> authorHits = _authorHits(state.repos);
    if (repoHits.isEmpty && authorHits.isEmpty) {
      return const _EmptySearchResult(key: ValueKey<String>('community_search_no_result'));
    }
    return _CommunitySearchResults(
      viewerId: ref.watch(communityUserIdProvider),
      authors: authorHits,
      repos: repoHits,
      onOpenAuthor: (CommunityRepo repo) =>
          context.push<void>(authorPath(repo.authorId, repo.authorName)),
      onOpenRepo: (CommunityRepo repo) => context.push<void>('/repo/${repo.id}'),
      onToggleStar: (CommunityRepo repo) => _toggleStar(repo),
    );
  }

  /// 卡片集命中：只看标题与简介（作者走单独一段）。
  List<CommunityRepo> _repoFilter(List<CommunityRepo> repos) {
    final String needle = _keyword.toLowerCase();
    return <CommunityRepo>[
      for (final CommunityRepo repo in repos)
        if (repo.title.toLowerCase().contains(needle) ||
            repo.description.toLowerCase().contains(needle))
          repo,
    ];
  }

  /// 作者命中：按作者去重，每个作者只留一条（用他最近更新的那个仓库代表）。
  List<CommunityRepo> _authorHits(List<CommunityRepo> repos) {
    final String needle = _keyword.toLowerCase();
    final Set<String> seen = <String>{};
    final List<CommunityRepo> hits = <CommunityRepo>[];
    for (final CommunityRepo repo in repos) {
      if (!repo.authorName.toLowerCase().contains(needle)) continue;
      if (!seen.add(repo.authorId)) continue;
      hits.add(repo);
    }
    return hits;
  }

  Future<void> _toggleStar(CommunityRepo repo) async {
    try {
      await ref.read(communityPlazaControllerProvider.notifier).toggleStar(repo.id);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text(AppStringsCommunity.communityStarFailed)));
      }
    }
  }
}

class _PlazaSearchBar extends StatelessWidget {
  const _PlazaSearchBar({
    required this.controller,
    required this.hasKeyword,
    required this.onKeywordChanged,
    required this.onClearKeyword,
  });

  final TextEditingController controller;
  final bool hasKeyword;
  final ValueChanged<String> onKeywordChanged;
  final VoidCallback onClearKeyword;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: <Widget>[
            const SizedBox(width: 12),
            Icon(Icons.search, size: 20, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: TextField(
                key: const ValueKey<String>('community_search_field'),
                controller: controller,
                onChanged: onKeywordChanged,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: AppStringsCommunity.communitySearchHint,
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (hasKeyword)
              IconButton(
                key: const ValueKey<String>('community_search_clear'),
                tooltip: AppStrings.actionClear,
                onPressed: onClearKeyword,
                icon: const Icon(Icons.close, size: 18),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ),
    );
  }
}

class _PlazaList extends StatelessWidget {
  const _PlazaList({
    required this.viewerId,
    required this.repos,
    required this.hasMore,
    required this.loadingMore,
    required this.onLoadMore,
    required this.onToggleStar,
  });

  final String? viewerId;
  final List<CommunityRepo> repos;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback onLoadMore;
  final ValueChanged<CommunityRepo> onToggleStar;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        // 触底前 200px 预取下一页；与书架列表同一套阈值。
        if (notification.metrics.axis == Axis.vertical &&
            notification.metrics.extentAfter < 200 &&
            hasMore &&
            !loadingMore) {
          onLoadMore();
        }
        return false;
      },
      child: ListView.separated(
        key: const ValueKey<String>('community_repo_list'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: repos.length,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10),
        itemBuilder: (BuildContext context, int index) {
          final CommunityRepo repo = repos[index];
          return _plazaRow(
            repo: repo,
            viewerId: viewerId,
            onOpenRepo: (CommunityRepo item) => context.push<void>('/repo/${item.id}'),
            onOpenAuthor: (CommunityRepo item) => context.push<void>(authorPathOf(item)),
            onToggleStar: onToggleStar,
          );
        },
      ),
    );
  }
}

/// 广场上的一条仓库。「自己的仓库不显示星标」这条规则只写在这里（D26），
/// 普通列表与搜索结果都走它，避免两处各写一份 `showStar` 判断。
Widget _plazaRow({
  required CommunityRepo repo,
  required String? viewerId,
  required ValueChanged<CommunityRepo> onOpenRepo,
  required ValueChanged<CommunityRepo> onOpenAuthor,
  required ValueChanged<CommunityRepo> onToggleStar,
}) {
  return CommunityPlazaRow(
    repo: repo,
    showStar: !repo.isOwnedBy(viewerId),
    onTap: () => onOpenRepo(repo),
    onToggleStar: () => onToggleStar(repo),
    onTapAuthor: () => onOpenAuthor(repo),
  );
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

class _EmptySearchResult extends StatelessWidget {
  const _EmptySearchResult({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: const CommunityEmptyState(
            title: AppStringsCommunity.communitySearchEmptyTitle,
            subtitle: AppStringsCommunity.communitySearchEmptySubtitle,
          ),
        ),
      ],
    );
  }
}

/// 搜索结果：作者一段、卡片集一段。
///
/// 与首页搜索「文件夹 / 卡片集 / 卡片」的分区同构：作者名命中不再混进卡片集结果，
/// 免得搜「test」时既看到人又看到他的每个仓库，分不清在搜什么。
class _CommunitySearchResults extends StatelessWidget {
  const _CommunitySearchResults({
    required this.viewerId,
    required this.authors,
    required this.repos,
    required this.onOpenAuthor,
    required this.onOpenRepo,
    required this.onToggleStar,
  });

  /// 当前账号：用来判断「是不是自己的仓库」。
  final String? viewerId;

  /// 作者命中，每个作者一条（用其最近更新的仓库代表）。
  final List<CommunityRepo> authors;

  /// 卡片集命中（标题 / 简介）。
  final List<CommunityRepo> repos;

  final ValueChanged<CommunityRepo> onOpenAuthor;
  final ValueChanged<CommunityRepo> onOpenRepo;
  final ValueChanged<CommunityRepo> onToggleStar;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey<String>('community_search_results'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: <Widget>[
        if (authors.isNotEmpty) ...<Widget>[
          _SectionHeader(
            sectionKey: 'community_section_authors',
            title: AppStringsCommunity.communitySectionAuthors,
            count: authors.length,
          ),
          for (final CommunityRepo repo in authors)
            _AuthorHitRow(repo: repo, onTap: () => onOpenAuthor(repo)),
        ],
        if (repos.isNotEmpty) ...<Widget>[
          _SectionHeader(
            sectionKey: 'community_section_repos',
            title: AppStringsCommunity.communitySectionRepos,
            count: repos.length,
          ),
          for (final CommunityRepo repo in repos)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _plazaRow(
                repo: repo,
                viewerId: viewerId,
                onOpenRepo: onOpenRepo,
                onOpenAuthor: onOpenAuthor,
                onToggleStar: onToggleStar,
              ),
            ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.sectionKey, required this.title, required this.count});

  final String sectionKey;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      key: ValueKey<String>(sectionKey),
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        '$title · $count',
        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// 搜索命中的一条作者：点头像区进作者主页。
class _AuthorHitRow extends StatelessWidget {
  const _AuthorHitRow({required this.repo, required this.onTap});

  final CommunityRepo repo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          key: ValueKey<String>('community_author_hit_${repo.authorId}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                Icon(Icons.person_outline, size: 22, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(repo.authorName, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(
                        AppStringsCommunity.communityAuthorOpenHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
