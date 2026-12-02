import '../../../cards/domain/card.dart';
import '../../../decks/domain/deck.dart';
import '../../domain/community_repo.dart';
import '../../domain/community_repository.dart';

/// 把本地卡片集的当前内容推送到已发布的社区仓库（`version` +1）。
final class PushRepoUseCase {
  const PushRepoUseCase(this._community);

  final CommunityRepository _community;

  Future<CommunityRepo> call({
    required String repoId,
    required String authorId,
    required Deck deck,
    required List<Card> cards,
  }) {
    return _community.pushRepo(
      repoId,
      authorId: authorId,
      title: deck.title,
      description: deck.description,
      color: deck.color,
      cardType: deck.cardType,
      config: deck.config,
      cards: <CardFields>[for (final Card card in cards) card.fields],
    );
  }
}
