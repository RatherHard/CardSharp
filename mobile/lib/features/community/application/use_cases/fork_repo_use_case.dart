import '../../../cards/domain/card.dart';
import '../../../decks/application/use_cases/import_deck_use_case.dart';
import '../../../decks/domain/deck.dart';
import '../../../decks/domain/deck_import.dart';
import '../../domain/community_repo.dart';
import '../../domain/community_repo_card.dart';
import '../../domain/community_repository.dart';

class ForkRepoResult {
  const ForkRepoResult({required this.repo, required this.deck});

  final CommunityRepo repo;
  final Deck deck;
}

/// fork 一个社区仓库：先在共享库复制出新仓库，再把快照导入本地书架。
///
/// fork 出来的本地卡片集 `source_key = 新仓库 id`，之后作者改本地内容再「推送」，
/// 改的是自己这份 fork，不影响原作者（决策 D4）。
final class ForkRepoUseCase {
  const ForkRepoUseCase(this._community, this._importDecks);

  final CommunityRepository _community;
  final ImportDeckUseCase _importDecks;

  Future<ForkRepoResult> call({
    required String repoId,
    required String userId,
    required String localTitle,
  }) async {
    final CommunityRepo forked = await _community.forkRepo(
      repoId,
      newAuthorId: userId,
      // 本期作者展示名 = 登录名（决策 D13）。
      newAuthorName: userId,
    );
    try {
      final List<CommunityRepoCard> cards = await _community.fetchRepoCards(repoId);
      final Deck deck = await _importDecks(
        DeckImport(
          title: localTitle,
          description: forked.description,
          color: forked.color,
          sourceKey: forked.id,
          cards: <CardFields>[for (final CommunityRepoCard card in cards) card.fields],
        ),
      );
      // 记下「这个 fork 对应本地哪个卡片集」，之后从卡片集详情页也能推送。
      await _community.bindSourceDeck(forked.id, deck.id);
      return ForkRepoResult(repo: forked, deck: deck);
    } on Object {
      // 导入本地失败（比如同名卡片集已存在）时，把刚建的 fork 仓库回滚掉，
      // 否则共享库里会留下一条没有本地内容的孤儿 fork。
      await _community.deleteRepo(forked.id);
      rethrow;
    }
  }
}
