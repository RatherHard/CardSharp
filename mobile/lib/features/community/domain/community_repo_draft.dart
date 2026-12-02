import '../../cards/domain/card.dart';

/// 发布/推送时提交给社区数据源的一份完整快照。
///
/// 由应用层从本地 `Deck` + `Card` 组装（`PublishRepoUseCase` / `PushRepoUseCase`），
/// 数据层只负责把这份快照落进 `community_repos` + `community_repo_cards`。
class CommunityRepoDraft {
  const CommunityRepoDraft({
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.description,
    required this.color,
    required this.cardType,
    required this.config,
    required this.sourceDeckId,
    required this.cards,
  });

  final String authorId;
  final String authorName;
  final String title;
  final String description;
  final String color;
  final String cardType;
  final Map<String, dynamic> config;

  /// 作者本地卡片集 id（发布时写入，用于「这个集是否已发布 / 该推送哪个仓库」）。
  final String sourceDeckId;

  /// 卡片快照，顺序即 `sort_order`。
  final List<CardFields> cards;
}
