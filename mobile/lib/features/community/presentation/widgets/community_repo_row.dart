import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../decks/presentation/widgets/deck_cover.dart';
import '../../domain/community_repo.dart';

/// 社区仓库列表（我的仓库 / 收藏）里的一行：封面 + 标题 + 作者/卡片数 + 社交计数。
class CommunityRepoRow extends StatelessWidget {
  const CommunityRepoRow({
    required this.repo,
    required this.onTap,
    this.statusLine,
    this.onTapAuthor,
    this.trailing,
    this.rowKeyPrefix = 'mine_repo_row',
    super.key,
  });

  final CommunityRepo repo;
  final VoidCallback onTap;

  /// 可选的社区状态行（「我的仓库」用，口径与卡片集详情一致）。
  final String? statusLine;

  /// 点作者名进创作者主页；null 时作者名只是文字。
  final VoidCallback? onTapAuthor;

  /// 行尾组件（默认一个箭头；创作者主页会多放一个星标）。
  final Widget? trailing;

  /// 行 Key 的前缀：同一条组件被「我的仓库」「收藏」「创作者主页」共用，
  /// 三个页面的 Key 语义不同，由调用方指定。
  final String rowKeyPrefix;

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
        key: ValueKey<String>('${rowKeyPrefix}_${repo.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 52,
                height: 64,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: DeckCover(tint: deckTint(repo.color)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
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
                    if (onTapAuthor == null)
                      Text(
                        AppStringsCommunity.communityRepoMeta(repo.authorName, repo.cardCount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      )
                    else
                      // 作者名单独可点，卡片数跟在后面（拆成两段文案，避免富文本手势）。
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: InkWell(
                              key: ValueKey<String>('community_author_row_${repo.id}'),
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
                    if (statusLine != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        statusLine!,
                        key: ValueKey<String>('repo_status_${repo.id}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary),
                      ),
                    ],
                  ],
                ),
              ),
              trailing ?? Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
