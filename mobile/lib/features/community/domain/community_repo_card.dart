import '../../cards/domain/card.dart';

/// 仓库里的一张卡片快照（`community_repo_cards` 一行）。
///
/// `fields` 直接复用本地 `CardFields` 的 JSON 形状（决策 §四），发布与下载时
/// 无需转换，所以这里只包一层「属于哪个仓库、排第几」，不新建 DTO。
class CommunityRepoCard {
  const CommunityRepoCard({
    required this.id,
    required this.repoId,
    required this.sortOrder,
    required this.fields,
  });

  final String id;
  final String repoId;
  final int sortOrder;
  final CardFields fields;
}
