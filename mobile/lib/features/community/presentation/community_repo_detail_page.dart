import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Card;

import '../../../core/di/repository_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../cards/application/cards_controller.dart';
import '../../cards/domain/card.dart';
import '../../decks/application/deck_list_state.dart';
import '../../decks/domain/deck_repository.dart';
import '../../decks/application/decks_controller.dart';
import '../../decks/domain/deck.dart';
import '../../decks/presentation/widgets/deck_cover.dart';
import '../application/community_providers.dart';
import '../application/use_cases/fork_repo_use_case.dart';
import '../domain/community_repo.dart';
import '../domain/community_repo_card.dart';
import '../domain/community_repository.dart';
import 'widgets/community_repo_card_row.dart';
import 'widgets/community_state_views.dart';

/// 社区仓库详情（顶层全屏路由 `/repo/:repoId`，不保留底部导航，决策 §四）。
///
/// 详情页是 star / 下载 / Fork 的唯一操作入口，按钮统一走二次确认。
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
    final bool isOwn = repo.authorId == userId;
    final AsyncValue<CommunityViewerState> viewerAsync = ref.watch(
      communityViewerStateProvider(repo.id),
    );
    final CommunityViewerState viewer =
        viewerAsync.value ?? const CommunityViewerState(starred: false);
    final AsyncValue<List<CommunityRepoCard>> cardsAsync = ref.watch(
      communityRepoCardsProvider(repo.id),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        _Header(
          repo: repo,
          starred: viewer.starred,
          isOwn: isOwn,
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
        _Actions(
          repo: repo,
          isOwn: isOwn,
          downloadedDeckId: viewer.downloadedDeckId,
          onDownload: () => _download(context, ref, userId),
          onFork: () => _fork(context, ref, userId),
          onPush: () => _push(context, ref, userId),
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

  Future<void> _toggleStar(BuildContext context, WidgetRef ref, String? userId) async {
    if (userId == null) return;
    final CommunityRepository repository = ref.read(communityRepositoryProvider);
    try {
      await repository.setStar(repo.id, userId: userId, starred: !_isStarred(ref));
      ref.invalidate(communityRepoDetailProvider(repo.id));
      ref.invalidate(communityViewerStateProvider(repo.id));
      ref.invalidate(mineStarReposProvider);
      ref.invalidate(communityPlazaControllerProvider);
    } on Object {
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityStarFailed);
    }
  }

  bool _isStarred(WidgetRef ref) =>
      ref.read(communityViewerStateProvider(repo.id)).value?.starred ?? false;

  Future<void> _download(BuildContext context, WidgetRef ref, String? userId) async {
    if (userId == null) return;
    final bool confirmed = await _confirm(
      context,
      title: AppStringsCommunity.communityDownloadTitle,
      message: AppStringsCommunity.communityDownloadConfirm(repo.title),
    );
    if (!confirmed) return;
    try {
      await ref.read(downloadRepoUseCaseProvider)(repoId: repo.id, userId: userId);
      ref.invalidate(communityViewerStateProvider(repo.id));
      ref.invalidate(communityRepoDetailProvider(repo.id));
      ref.invalidate(communityPlazaControllerProvider);
      ref.invalidate(decksControllerProvider);
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityDownloadSuccess);
    } on DeckException catch (error) {
      if (!context.mounted) return;
      // 书架里已有同名卡片集（比如先下载过、又做了 fork）：给出可操作的提示。
      _showMessage(
        context,
        error.failure == DeckFailure.duplicateTitle
            ? AppStringsCommunity.communityDownloadDuplicateTitle
            : AppStringsCommunity.communityDownloadFailed,
      );
    } on Object {
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityDownloadFailed);
    }
  }

  Future<void> _fork(BuildContext context, WidgetRef ref, String? userId) async {
    if (userId == null) return;
    final bool confirmed = await _confirm(
      context,
      title: AppStringsCommunity.communityForkTitle,
      message: AppStringsCommunity.communityForkConfirm(repo.title),
    );
    if (!confirmed) return;
    try {
      final ForkRepoResult result = await ref.read(forkRepoUseCaseProvider)(
        repoId: repo.id,
        userId: userId,
        localTitle: AppStringsCommunity.communityForkDeckTitle(repo.title),
      );
      ref.invalidate(mineForkReposProvider);
      ref.invalidate(mineOwnReposProvider);
      ref.invalidate(communityPlazaControllerProvider);
      ref.invalidate(decksControllerProvider);
      if (context.mounted) {
        _showMessage(context, AppStringsCommunity.communityForkSuccess);
        await context.push<void>('/repo/${result.repo.id}');
      }
    } on Object {
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityForkFailed);
    }
  }

  Future<void> _push(BuildContext context, WidgetRef ref, String? userId) async {
    if (userId == null) return;
    final Deck? deck = await _localDeck(ref);
    if (deck == null) {
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityOwnRepoHint);
      return;
    }
    // 详情页是独立路由，卡片列表没被预加载过，必须先取再推，否则会把仓库推成空集。
    final List<Card> cards = await ref.read(cardsForDeckProvider(deck.id).future);
    if (!context.mounted) return;
    final bool confirmed = await _confirm(
      context,
      title: AppStringsCommunity.communityPushTitle,
      message: AppStringsCommunity.communityPushConfirm(repo.title),
    );
    if (!confirmed) return;
    try {
      await ref.read(pushRepoUseCaseProvider)(
        repoId: repo.id,
        authorId: userId,
        deck: deck,
        cards: cards,
      );
      ref.invalidate(communityRepoDetailProvider(repo.id));
      ref.invalidate(communityRepoCardsProvider(repo.id));
      ref.invalidate(communityPlazaControllerProvider);
      ref.invalidate(mineOwnReposProvider);
      ref.invalidate(publishedRepoForDeckProvider(deck.id));
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityPushSuccess);
    } on Object {
      if (context.mounted) _showMessage(context, AppStringsCommunity.communityPushFailed);
    }
  }

  /// 当前用户名下、与这个仓库绑定的本地卡片集（等书架加载完成再找）。
  Future<Deck?> _localDeck(WidgetRef ref) async {
    final String? sourceDeckId = repo.sourceDeckId;
    if (sourceDeckId == null) return null;
    final DeckListState state = await ref.read(decksControllerProvider.future);
    for (final Deck deck in state.decks) {
      if (deck.id == sourceDeckId) return deck;
    }
    return null;
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.repo,
    required this.starred,
    required this.isOwn,
    required this.onToggleStar,
  });

  final CommunityRepo repo;
  final bool starred;
  final bool isOwn;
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
              Text(
                '${AppStringsCommunity.communityDetailAuthorPrefix}${repo.authorName}',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Text(
                // 作者上一行已用 @作者 展示，这里只留卡数，避免同一行重复作者名。
                AppStrings.deckCardCount(repo.cardCount),
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(
                AppStringsCommunity.communityRepoStats(
                  repo.starCount,
                  repo.downloadCount,
                  repo.forkCount,
                ),
                style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonalIcon(
                  key: const ValueKey<String>('community_star_button'),
                  onPressed: isOwn ? null : onToggleStar,
                  icon: Icon(starred ? Icons.star_rounded : Icons.star_border_rounded, size: 18),
                  label: Text(
                    starred
                        ? AppStringsCommunity.communityDetailStarred
                        : AppStringsCommunity.communityDetailStar,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.repo,
    required this.isOwn,
    required this.downloadedDeckId,
    required this.onDownload,
    required this.onFork,
    required this.onPush,
  });

  final CommunityRepo repo;
  final bool isOwn;
  final String? downloadedDeckId;
  final VoidCallback onDownload;
  final VoidCallback onFork;
  final VoidCallback onPush;

  @override
  Widget build(BuildContext context) {
    if (isOwn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FilledButton.tonal(
            key: const ValueKey<String>('community_push_button'),
            onPressed: onPush,
            child: const Text(AppStringsCommunity.communityPushAction),
          ),
          const SizedBox(height: 6),
          Text(
            AppStringsCommunity.communityOwnRepoHint,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      );
    }
    return Row(
      children: <Widget>[
        FilledButton(
          key: const ValueKey<String>('community_download_button'),
          onPressed: downloadedDeckId == null ? onDownload : null,
          child: Text(
            downloadedDeckId == null
                ? AppStringsCommunity.communityDetailDownload
                : AppStringsCommunity.communityDetailDownloaded,
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          key: const ValueKey<String>('community_fork_button'),
          onPressed: onFork,
          child: const Text(AppStringsCommunity.communityDetailFork),
        ),
      ],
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
