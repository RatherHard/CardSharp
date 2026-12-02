import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../decks/presentation/widgets/deck_cover.dart';
import '../../domain/community_repo.dart';

/// 社区仓库列表（我的仓库 / 收藏）里的一行：封面 + 标题 + 作者/卡片数 + 社交计数。
class CommunityRepoRow extends StatelessWidget {
  const CommunityRepoRow({required this.repo, required this.onTap, this.statusLine, super.key});

  final CommunityRepo repo;
  final VoidCallback onTap;

  /// 可选的社区状态行（「我的仓库」用，口径与卡片集详情一致）。
  final String? statusLine;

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
        key: ValueKey<String>('mine_repo_row_${repo.id}'),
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
                    Text(
                      AppStringsCommunity.communityRepoMeta(repo.authorName, repo.cardCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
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
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
