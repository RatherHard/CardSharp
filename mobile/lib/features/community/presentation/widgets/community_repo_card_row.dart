import 'package:material_ui/material_ui.dart';

import '../../domain/community_repo_card.dart';

/// 仓库详情里的一张卡片：圆角长条，左侧序号，右侧明文。
///
/// 与卡片集详情列表（`deck_detail_page.dart` 的 `_CardBar`）视觉一致；
/// 社区侧只需要只读展示，所以不带多选/长按。
class CommunityRepoCardRow extends StatelessWidget {
  const CommunityRepoCardRow({required this.card, required this.index, super.key});

  final CommunityRepoCard card;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: 56,
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 40,
                child: Text(
                  '${index + 1}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  card.fields.plaintext,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
