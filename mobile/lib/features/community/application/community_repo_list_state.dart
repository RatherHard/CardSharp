import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_state.dart';
import '../domain/community_repo.dart';

/// 仓库列表状态：已加载的仓库 + 下一页游标 + 是否正在加载更多。
///
/// 与 `DeckListState` 同样的理由：这三样都属于「列表状态」，放在页面里各存一份
/// 容易与数据不同步。这里手写 `copyWith`（不用 freezed）：只有三个字段，
/// 省一次代码生成。
class CommunityRepoListState {
  const CommunityRepoListState({required this.repos, this.nextCursor, this.loadingMore = false});

  final List<CommunityRepo> repos;
  final String? nextCursor;
  final bool loadingMore;

  bool get hasMore => nextCursor != null;

  CommunityRepoListState withLoadingMore(bool loading) =>
      CommunityRepoListState(repos: repos, nextCursor: nextCursor, loadingMore: loading);

  /// 追加下一页；[cursor] 为 null 表示到底。
  CommunityRepoListState append(List<CommunityRepo> more, {required String? cursor}) =>
      CommunityRepoListState(repos: <CommunityRepo>[...repos, ...more], nextCursor: cursor);

  /// 替换列表里同 id 的一条（star 后用最新计数覆盖；乐观更新也用这个）。
  CommunityRepoListState replaceRepo(CommunityRepo repo) => CommunityRepoListState(
    repos: <CommunityRepo>[
      for (final CommunityRepo item in repos) item.id == repo.id ? repo : item,
    ],
    nextCursor: nextCursor,
    loadingMore: loadingMore,
  );
}

/// 当前登录用户 id；未登录为 null。
///
/// 社区层多个 provider 都要「这笔操作是谁做的」，集中一处推导，避免各自
/// 去读登录态。core 层不依赖 auth，所以放在社区应用层而不是 `core/di`。
final Provider<String?> communityUserIdProvider = Provider<String?>((Ref ref) {
  final AuthState? auth = ref.watch(authControllerProvider).value;
  return auth is AuthAuthenticated ? auth.user.id : null;
});
