import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/network/page.dart';
import '../domain/community_repo.dart';

/// 社区广场第一页。
///
/// 本轮广场只做「往下翻一屏」，加载更多随仓库详情一起补（决策 M2 范围）；
/// watch 仓储端口而不是实现类，测试里直接覆盖端口即可。
final FutureProvider<PagedResult<CommunityRepo>> communityPlazaProvider =
    FutureProvider<PagedResult<CommunityRepo>>((Ref ref) {
      return ref.watch(communityRepositoryProvider).fetchRepos();
    });
