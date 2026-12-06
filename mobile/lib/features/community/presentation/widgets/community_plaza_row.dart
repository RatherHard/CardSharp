import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../domain/community_repo.dart';

/// 社区广场列表里的一条仓库。
///
/// 展示顺序按「先认人、再认内容」：大标题是仓库名，副标题是 README 简介，
/// 最后两行是作者/卡片数与社交计数；卡片内容进详情页才看。
///
/// 看自己的仓库和看别人的仓库一样：自己也可以收藏自己的仓库（决策 D16）。
class CommunityPlazaRow extends StatelessWidget {
  const CommunityPlazaRow({
    required this.repo,
    required this.onTap,
    required this.onToggleStar,
    this.onTapAuthor,
    this.showStar = true,
    super.key,
  });

  final CommunityRepo repo;
  final VoidCallback onTap;
  final VoidCallback onToggleStar;

  /// 点作者名进创作者主页；null 表示不可点（保持纯展示）。
  final VoidCallback? onTapAuthor;

  /// 自己的仓库不显示星标（维护者 2026-12-05）。
  final bool showStar;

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
                    // 作者名单独一段、可点进创作者主页；卡片数跟在后面
                    // （拆成两段文案，避免在一行文字里做「只有作者名可点」的富文本手势）。
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: InkWell(
                            key: ValueKey<String>('community_author_${repo.authorId}'),
                            onTap: onTapAuthor,
                            child: Text(
                              repo.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary),
                            ),
                          ),
                        ),
                        Text(
                          AppStringsCommunity.communityAuthorCountInline(repo.cardCount),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStringsCommunity.communityRepoStats(repo.starCount, repo.downloadCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (showStar) ...<Widget>[
                const SizedBox(width: 4),
                IconButton(
                  key: ValueKey<String>('community_star_button_${repo.id}'),
                  visualDensity: VisualDensity.compact,
                  onPressed: onToggleStar,
                  // 收藏用主题色，避免再出现硬编码色值（设计 §11 界面 tokens）。
                  icon: Icon(
                    repo.starredByMe ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 22,
                    color: repo.starredByMe ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
