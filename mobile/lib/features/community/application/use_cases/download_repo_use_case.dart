import '../../../cards/domain/card.dart';
import '../../../decks/application/use_cases/import_deck_use_case.dart';
import '../../../decks/domain/deck.dart';
import '../../../decks/domain/deck_import.dart';
import '../../domain/community_repo.dart';
import '../../domain/community_repo_card.dart';
import '../../domain/community_repository.dart';

/// 把社区仓库整份拉到本地书架。
///
/// 复用现有导入链路（`ImportDeckUseCase`，决策 §四）：`source_key = repo.id`，
/// 首次下载新建卡片集，重复下载整条覆盖，因此下载不会产生重复卡片集。
/// 下载完成后记一条 `download` 关系，详情页据此显示「已下载到书架」。
final class DownloadRepoUseCase {
  const DownloadRepoUseCase(this._community, this._importDecks);

  final CommunityRepository _community;
  final ImportDeckUseCase _importDecks;

  Future<Deck> call({required String repoId, required String userId}) async {
    final CommunityRepo repo = await _community.fetchRepo(repoId, viewerId: userId);
    final List<CommunityRepoCard> cards = await _community.fetchRepoCards(repoId);
    final Deck deck = await _importDecks(
      DeckImport(
        title: repo.title,
        description: repo.description,
        color: repo.color,
        // 权威编号用仓库 id：同一仓库再次下载命中同一条本地卡片集。
        sourceKey: repoId,
        cards: <CardFields>[for (final CommunityRepoCard card in cards) card.fields],
      ),
    );
    await _community.recordDownload(repoId, userId: userId, localDeckId: deck.id);
    return deck;
  }
}
