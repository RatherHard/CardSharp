import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/community_repo.dart';
import 'community_state_views.dart';

/// 「收藏」与「我的仓库」共用的列表骨架：加载 / 错误 / 空态 / 列表四种状态。
///
/// 两页的差异只在数据源、行内容和刷新动作，这里只收口状态切换，避免各写一份。
class CommunityRepoListShell extends ConsumerWidget {
  const CommunityRepoListShell({
    required this.reposAsync,
    required this.rowBuilder,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.errorTitle,
    required this.onRetry,
    required this.listKey,
    required this.emptyKey,
    required this.errorKey,
    required this.retryKey,
    this.listPadding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    super.key,
  });

  final AsyncValue<List<CommunityRepo>> reposAsync;
  final Widget Function(BuildContext context, CommunityRepo repo) rowBuilder;
  final String emptyTitle;
  final String emptySubtitle;
  final String errorTitle;
  final VoidCallback onRetry;
  final ValueKey<String> listKey;
  final ValueKey<String> emptyKey;
  final ValueKey<String> errorKey;
  final ValueKey<String> retryKey;
  final EdgeInsets listPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double halfHeight = MediaQuery.sizeOf(context).height * 0.5;
    return reposAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) => ListView(
        children: <Widget>[
          SizedBox(
            height: halfHeight,
            child: CommunityErrorState(
              key: errorKey,
              retryKey: retryKey,
              title: errorTitle,
              onRetry: onRetry,
            ),
          ),
        ],
      ),
      data: (List<CommunityRepo> repos) => repos.isEmpty
          ? ListView(
              children: <Widget>[
                SizedBox(
                  height: halfHeight,
                  child: CommunityEmptyState(
                    key: emptyKey,
                    title: emptyTitle,
                    subtitle: emptySubtitle,
                  ),
                ),
              ],
            )
          : ListView.separated(
              key: listKey,
              padding: listPadding,
              itemCount: repos.length,
              separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) => rowBuilder(context, repos[index]),
            ),
    );
  }
}
