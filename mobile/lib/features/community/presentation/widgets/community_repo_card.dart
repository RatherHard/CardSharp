import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../decks/presentation/widgets/deck_cover.dart';
import '../../domain/community_repo.dart';

/// 社区广场网格里的仓库卡片。
///
/// 视觉沿用书架卡片（`DeckTile` + `DeckCover`）的语言，但多一层社交信息：
/// 作者、收藏/下载/Fork 计数和收藏按钮。自己的仓库禁用收藏按钮。
class CommunityRepoCard extends StatelessWidget {
  const CommunityRepoCard({
    required this.repo,
    required this.isOwn,
    required this.onTap,
    required this.onToggleStar,
    super.key,
  });

  final CommunityRepo repo;
  final bool isOwn;
  final VoidCallback onTap;
  final VoidCallback onToggleStar;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        key: ValueKey<String>('community_repo_${repo.id}'),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  DeckCover(tint: deckTint(repo.color)),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: _StarButton(
                      key: ValueKey<String>('community_star_button_${repo.id}'),
                      repo: repo,
                      isOwn: isOwn,
                      onPressed: onToggleStar,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    repo.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStringsCommunity.communityRepoMeta(repo.authorName, repo.cardCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStringsCommunity.communityRepoStats(
                      repo.starCount,
                      repo.downloadCount,
                      repo.forkCount,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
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

/// 卡片右上角的收藏按钮；自己的仓库置灰（不能收藏自己的仓库）。
class _StarButton extends StatelessWidget {
  const _StarButton({required this.repo, required this.isOwn, required this.onPressed, super.key});

  final CommunityRepo repo;
  final bool isOwn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Material(
      color: scheme.surface.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      child: IconButton(
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 32, height: 32),
        tooltip: isOwn ? AppStringsCommunity.communityOwnRepoHint : null,
        onPressed: isOwn ? null : onPressed,
        icon: Icon(
          repo.starredByMe ? Icons.star_rounded : Icons.star_border_rounded,
          size: 20,
          color: repo.starredByMe
              ? const Color(0xFFF59E0B)
              : isOwn
              ? scheme.outline
              : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
