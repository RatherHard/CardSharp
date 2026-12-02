import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import 'widgets/community_plaza_row.dart';
import 'widgets/community_state_views.dart';

/// 社区广场（底部 Tab 3）：浏览所有公开仓库，进入详情做 star / 下载 / Fork。
///
/// 列表本身只管「展示 + 触底加载」，写操作都在详情页做（决策 §四：详情页是
/// 唯一操作入口）；每条只保留最轻的 star 快捷按钮。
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
    final String? userId = ref.watch(communityUserIdProvider);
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
                  _buildList(value, userId),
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

  Widget _buildList(CommunityRepoListState state, String? userId) {
    final List<CommunityRepo> repos = _filter(state.repos);
    if (repos.isEmpty) {
      return _keyword.isEmpty
          ? const _EmptyPlaza()
          : const _EmptySearchResult(key: ValueKey<String>('community_search_no_result'));
    }
    return _PlazaList(
      repos: repos,
      userId: userId,
      hasMore: state.hasMore,
      loadingMore: state.loadingMore,
      onLoadMore: () => ref.read(communityPlazaControllerProvider.notifier).loadMore(),
      onToggleStar: (CommunityRepo repo) => _toggleStar(repo),
    );
  }

  List<CommunityRepo> _filter(List<CommunityRepo> repos) {
    if (_keyword.isEmpty) {
      return repos;
    }
    final String needle = _keyword.toLowerCase();
    return <CommunityRepo>[
      for (final CommunityRepo repo in repos)
        if (_matches(repo, needle)) repo,
    ];
  }

  bool _matches(CommunityRepo repo, String needle) {
    return repo.title.toLowerCase().contains(needle) ||
        repo.description.toLowerCase().contains(needle) ||
        repo.authorName.toLowerCase().contains(needle);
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
    required this.repos,
    required this.userId,
    required this.hasMore,
    required this.loadingMore,
    required this.onLoadMore,
    required this.onToggleStar,
  });

  final List<CommunityRepo> repos;
  final String? userId;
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
          return CommunityPlazaRow(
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
