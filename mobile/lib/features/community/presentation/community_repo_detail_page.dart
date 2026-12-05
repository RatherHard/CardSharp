import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Card;

import '../../../core/l10n/app_strings.dart';
import '../../decks/application/decks_controller.dart';
import '../../decks/domain/deck.dart';
import '../../decks/domain/deck_repository.dart';
import '../../decks/presentation/widgets/deck_cover.dart';
import '../application/community_providers.dart';
import '../domain/community_repo.dart';
import '../domain/community_repo_card.dart';
import '../domain/community_repository.dart';
import 'author_page.dart';
import 'widgets/community_repo_card_row.dart';
import 'widgets/community_repo_status.dart';
import 'widgets/community_state_views.dart';

/// 社区仓库详情（顶层全屏路由 `/repo/:repoId`，不保留底部导航，决策 §四）。
///
/// 看自己的仓库和看别人的仓库完全一样：可以收藏、可以添加到书架；
/// 唯一的状态差异是「这个仓库的内容已经在书架上」时按钮变成不可点的
/// 「已添加到书架」（决策 D16）。
class CommunityRepoDetailPage extends ConsumerWidget {
  const CommunityRepoDetailPage({required this.repoId, super.key});

  final String repoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CommunityRepo> repoAsync = ref.watch(communityRepoDetailProvider(repoId));
    return Scaffold(
      appBar: AppBar(
        // 标题用仓库名；加载中先显示中性标题，避免出现「卡片列表」这类分区名。
        title: Text(repoAsync.value?.title ?? AppStringsCommunity.communityDetailTitle),
      ),
      body: repoAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => CommunityErrorState(
          key: const ValueKey<String>('community_detail_error'),
          retryKey: const ValueKey<String>('community_detail_retry'),
          title: AppStringsCommunity.communityDetailLoadFailed,
          onRetry: () => ref.invalidate(communityRepoDetailProvider(repoId)),
        ),
        data: (CommunityRepo repo) => _RepoDetail(repo: repo),
      ),
    );
  }
}

class _RepoDetail extends ConsumerWidget {
  const _RepoDetail({required this.repo});

  final CommunityRepo repo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final String? userId = ref.watch(communityUserIdProvider);
    final AsyncValue<CommunityViewerState> viewerAsync = ref.watch(
      communityViewerStateProvider(repo.id),
    );
    final CommunityViewerState viewer =
        viewerAsync.value ?? const CommunityViewerState(starred: false);
    // 收藏状态以共享覆盖层为准（一处改动，各页同帧一致）。
    final CommunityRepo shown = applyStarOverride(repo, ref.watch(communityStarControllerProvider));
    final bool onShelf = _isOnShelf(ref, viewer, userId);
    final AsyncValue<List<CommunityRepoCard>> cardsAsync = ref.watch(
      communityRepoCardsProvider(repo.id),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        _Header(
          repo: shown,
          starred: shown.starredByMe,
          // 自己的仓库不显示星标（维护者 2026-12-05：社区里不区分账号会让人误收藏自己）。
          showStar: !repo.isOwnedBy(userId),
          onToggleStar: () => _toggleStar(context, ref, userId),
        ),
        const SizedBox(height: 16),
        Text(
          repo.description.isEmpty
              ? AppStringsCommunity.communityRepoNoDescription
              : repo.description,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        // 自己的仓库显示上传状态（与「我的仓库」列表同口径，D25）。
        if (repo.isOwnedBy(userId)) ...<Widget>[
          // 自己的仓库：说清「这是你的」而不是「已添加到书架」，免得以为是从别人那下的。
          CommunityRepoStatusLine(
            key: const ValueKey<String>('repo_detail_status'),
            text: AppStringsCommunity.communityOwnRepoLine(shown.version),
          ),
          const SizedBox(height: 16),
        ],
        _ShelfActionButton(
          onShelf: onShelf,
          own: repo.isOwnedBy(userId),
          onAdd: () => _download(context, ref, userId),
        ),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Text(AppStringsCommunity.communityDetailCardsTitle, style: theme.textTheme.titleSmall),
            const Spacer(),
            Text(
              AppStringsCommunity.communityDetailVersion(repo.version, repo.authorName),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 8),
        cardsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (Object error, StackTrace stackTrace) => CommunityErrorState(
            key: const ValueKey<String>('community_detail_cards_error'),
            retryKey: const ValueKey<String>('community_detail_cards_retry'),
            title: AppStringsCommunity.communityDetailLoadFailed,
            onRetry: () => ref.invalidate(communityRepoCardsProvider(repo.id)),
          ),
          data: (List<CommunityRepoCard> cards) => cards.isEmpty
              ? const SizedBox(
                  height: 220,
                  child: CommunityEmptyState(
                    key: ValueKey<String>('repo_empty_cards'),
                    title: AppStringsCommunity.communityDetailEmptyCards,
                    subtitle: AppStringsCommunity.communityDetailEmptyCardsHint,
                  ),
                )
              : Column(
                  children: <Widget>[
                    for (int index = 0; index < cards.length; index++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: CommunityRepoCardRow(card: cards[index], index: index),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  /// 仓库内容是否已经在书架上。
  ///
  /// 两种情况算「在」：
  /// - 从社区添加过，且对应的本地卡片集还在（`downloadedDeckId` 指向的 deck 存在）；
  /// - 是自己发布的仓库，且发布来源的本地卡片集还在（`sourceDeckId` 命中）。
  ///
  /// 本地卡片集被删掉后，按钮会重新可用，可以再添加一次。
  bool _isOnShelf(WidgetRef ref, CommunityViewerState viewer, String? userId) {
    final List<Deck> decks = ref.watch(decksControllerProvider).value?.decks ?? const <Deck>[];
    if (decks.isEmpty) return false;
    final String? downloadedDeckId = viewer.downloadedDeckId;
    if (downloadedDeckId != null && decks.any((Deck deck) => deck.id == downloadedDeckId)) {
      return true;
    }
    final String? sourceDeckId = repo.sourceDeckId;
    return sourceDeckId != null &&
        repo.isOwnedBy(userId) &&
        decks.any((Deck deck) => deck.id == sourceDeckId);
  }

  Future<void> _toggleStar(BuildContext context, WidgetRef ref, String? userId) async {
    if (userId == null) return;
    try {
      await ref.read(communityStarControllerProvider.notifier).toggle(repo);
    } on CommunityException catch (error) {
      if (!context.mounted) return;
      _showMessage(
        context,
        error.failure == CommunityFailure.selfStar
            ? AppStringsCommunity.communitySelfStarForbidden
            : AppStringsCommunity.communityStarFailed,
      );
    } on Object {
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityStarFailed);
    }
  }

  Future<void> _download(BuildContext context, WidgetRef ref, String? userId) async {
    if (userId == null) return;
    final bool confirmed = await _confirm(
      context,
      title: AppStringsCommunity.communityAddToShelfTitle,
      message: AppStringsCommunity.communityAddToShelfConfirm(repo.title),
    );
    if (!confirmed) return;
    try {
      await ref.read(downloadRepoUseCaseProvider)(repoId: repo.id, userId: userId);
      ref.invalidate(communityViewerStateProvider(repo.id));
      ref.invalidate(communityRepoDetailProvider(repo.id));
      ref.invalidate(communityPlazaControllerProvider);
      ref.invalidate(mineOwnReposProvider);
      ref.invalidate(mineStarReposProvider);
      ref.invalidate(decksControllerProvider);
      if (context.mounted) {
        _showMessage(context, AppStringsCommunity.communityAddToShelfSuccess);
      }
    } on DeckException catch (error) {
      if (!context.mounted) return;
      // 书架里已有同名卡片集（比如先下载过、又改了名）：给出可操作的提示。
      _showMessage(
        context,
        error.failure == DeckFailure.duplicateTitle
            ? AppStringsCommunity.communityAddToShelfDuplicateTitle
            : AppStringsCommunity.communityAddToShelfFailed,
      );
    } on Object {
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityAddToShelfFailed);
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.repo,
    required this.starred,
    required this.showStar,
    required this.onToggleStar,
  });

  final CommunityRepo repo;
  final bool starred;

  /// 自己的仓库不显示星标。
  final bool showStar;
  final VoidCallback onToggleStar;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 96,
          height: 120,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: DeckCover(tint: deckTint(repo.color)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(repo.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              // 作者名可点：进创作者主页（顶层全屏路由，维护者 2026-12-05）。
              InkWell(
                key: const ValueKey<String>('community_author_detail'),
                onTap: () => context.push<void>(authorPathOf(repo)),
                child: Text(
                  AppStringsCommunity.communityDetailAuthorLine(repo.authorName),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                // 作者上一行已用 @作者 展示，这里只留卡数，避免同一行重复作者名。
                AppStrings.deckCardCount(repo.cardCount),
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(
                AppStringsCommunity.communityRepoStats(repo.starCount, repo.downloadCount),
                style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (showStar) ...<Widget>[
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonalIcon(
                    key: const ValueKey<String>('community_star_button'),
                    onPressed: onToggleStar,
                    icon: Icon(starred ? Icons.star_rounded : Icons.star_border_rounded, size: 18),
                    label: Text(
                      starred
                          ? AppStringsCommunity.communityDetailStarred
                          : AppStringsCommunity.communityDetailStar,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// 详情页唯一的动作：添加到书架 / 已添加到书架。
class _ShelfActionButton extends StatelessWidget {
  const _ShelfActionButton({required this.onShelf, required this.onAdd, this.own = false});

  final bool onShelf;
  final VoidCallback onAdd;

  /// 自己的仓库：文案换成「取回到书架 / 本地已有」，语义是恢复副本而不是下载别人的。
  final bool own;

  @override
  Widget build(BuildContext context) {
    final String label;
    if (own) {
      label = onShelf
          ? AppStringsCommunity.communityOwnShelfPresent
          : AppStringsCommunity.communityOwnShelfRestore;
    } else {
      label = onShelf
          ? AppStringsCommunity.communityDetailAddedToShelf
          : AppStringsCommunity.communityDetailAddToShelf;
    }
    return FilledButton(
      key: const ValueKey<String>('community_download_button'),
      onPressed: onShelf ? null : onAdd,
      child: Text(label),
    );
  }
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('community_confirm_cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('community_confirm_ok'),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(AppStrings.actionConfirm),
        ),
      ],
    ),
  );
  return result ?? false;
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
