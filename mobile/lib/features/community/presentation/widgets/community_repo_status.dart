import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../decks/domain/deck.dart';
import '../../domain/community_repo.dart';

/// 社区仓库的上传状态文案（决策 D25）。
///
/// 规则只有这一处：
/// - `sourceDeckId` 对应的本地卡片集还在书架 → 「已上传到社区 · vN」；
/// - 已经不在了 → 「本地卡片集已删除」；
/// - 书架还没加载完（`decks == null`）先按「已上传」显示，避免闪一下「已删除」。
String communityRepoStatusText({required CommunityRepo repo, required List<Deck>? decks}) {
  final String? sourceDeckId = repo.sourceDeckId;
  if (sourceDeckId != null && decks != null && !decks.any((Deck deck) => deck.id == sourceDeckId)) {
    return AppStringsCommunity.communityStatusLocalDeckMissing;
  }
  return AppStringsCommunity.communityStatusPublished(repo.version);
}

/// 状态行（云图标 + 文案），仓库详情页复用；Key 由调用方给（`repo_detail_status`）。
class CommunityRepoStatusLine extends StatelessWidget {
  const CommunityRepoStatusLine({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        Icon(Icons.cloud_done_outlined, size: 16, color: scheme.primary),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.primary)),
      ],
    );
  }
}
