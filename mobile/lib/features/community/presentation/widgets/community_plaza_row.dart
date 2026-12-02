import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../domain/community_repo.dart';

/// 社区广场列表里的一条仓库。
///
/// 展示顺序按「先认人、再认内容」：大标题是仓库名，副标题是 README 简介，
/// 最后一行是作者与卡片数；卡片内容进详情页才看。收藏按钮固定在行尾，
/// 自己的仓库置灰（不能收藏自己的仓库）。
class CommunityPlazaRow extends StatelessWidget {
  const CommunityPlazaRow({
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
    final String description = repo.description.trim().isEmpty
        ? AppStringsCommunity.communityRepoNoDescription
        : repo.description.trim();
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      repo.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStringsCommunity.communityRepoMeta(repo.authorName, repo.cardCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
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
              const SizedBox(width: 4),
              _StarButton(
                key: ValueKey<String>('community_star_button_${repo.id}'),
                repo: repo,
                isOwn: isOwn,
                onPressed: onToggleStar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 行尾的收藏按钮；自己的仓库置灰（不能收藏自己的仓库）。
class _StarButton extends StatelessWidget {
  const _StarButton({required this.repo, required this.isOwn, required this.onPressed, super.key});

  final CommunityRepo repo;
  final bool isOwn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: isOwn ? AppStringsCommunity.communityOwnRepoHint : null,
      onPressed: isOwn ? null : onPressed,
      icon: Icon(
        repo.starredByMe ? Icons.star_rounded : Icons.star_border_rounded,
        size: 22,
        color: repo.starredByMe
            ? const Color(0xFFF59E0B)
            : isOwn
            ? scheme.outline
            : scheme.onSurfaceVariant,
      ),
    );
  }
}
