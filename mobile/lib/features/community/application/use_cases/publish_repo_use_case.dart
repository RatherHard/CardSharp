import '../../../cards/domain/card.dart';
import '../../../decks/domain/deck.dart';
import '../../domain/community_repo.dart';
import '../../domain/community_repo_draft.dart';
import '../../domain/community_repository.dart';

/// 把本地卡片集发布成社区仓库（版本从 1 开始）。
///
/// 只写共享库快照，不动本地卡片集；同一卡片集重复发布会抛
/// `CommunityFailure.alreadyPublished`，此时应改用 [PushRepoUseCase] 推送更新。
final class PublishRepoUseCase {
  const PublishRepoUseCase(this._community);

  final CommunityRepository _community;

  Future<CommunityRepo> call({
    required String authorId,
    required String authorName,
    required Deck deck,
    required List<Card> cards,
  }) {
    return _community.publishRepo(
      CommunityRepoDraft(
        authorId: authorId,
        authorName: authorName,
        title: deck.title,
        description: deck.description,
        color: deck.color,
        cardType: deck.cardType,
        config: deck.config,
        sourceDeckId: deck.id,
        cards: <CardFields>[for (final Card card in cards) card.fields],
      ),
    );
  }
}
