import 'package:cardsharp/core/storage/app_database.dart';
import 'package:cardsharp/features/cards/data/local_card_repository.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/community/application/use_cases/fork_repo_use_case.dart';
import 'package:cardsharp/features/community/data/community_database.dart';
import 'package:cardsharp/features/community/data/local_community_repository.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/domain/community_repo_draft.dart';
import 'package:cardsharp/features/decks/application/use_cases/import_deck_use_case.dart';
import 'package:cardsharp/features/decks/data/local_deck_repository.dart';
import 'package:cardsharp/features/decks/domain/deck_import.dart';
import 'package:cardsharp/features/decks/domain/deck_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// fork 是「先建共享库仓库、再导入本地书架」两步，导入失败必须回滚，
/// 否则会留下没有本地内容的孤儿 fork（真机上已踩到：同名卡片集导致失败）。
void main() {
  late AppDatabase localDb;
  late CommunityDatabase communityDb;
  late LocalCommunityRepository community;
  late ImportDeckUseCase importDecks;
  late LocalDeckRepository decks;

  setUp(() {
    localDb = AppDatabase(NativeDatabase.memory());
    communityDb = CommunityDatabase(NativeDatabase.memory(), withPlaceholderRepos: false);
    community = LocalCommunityRepository(communityDb);
    decks = LocalDeckRepository(localDb);
    importDecks = ImportDeckUseCase(decks, LocalCardRepository(localDb));
  });

  tearDown(() async {
    await localDb.close();
    await communityDb.close();
  });

  test('导入本地失败时把刚 fork 出来的仓库回滚掉', () async {
    final CommunityRepo origin = await community.publishRepo(
      const CommunityRepoDraft(
        authorId: 'community-test2',
        authorName: 'community-test2',
        title: '五十音 · 清音入门',
        description: '',
        color: '',
        cardType: kMemoryCardType,
        config: <String, dynamic>{},
        sourceDeckId: 'seed-community-test2',
        cards: <CardFields>[
          CardFields(plaintext: 'あ', ciphertext: '', hint: '', extra: '', question: 'あ / ア'),
        ],
      ),
    );
    // 本地已有同名卡片集：fork 的导入会撞名，正好触发回滚。
    await decks.createDeck(title: '五十音 · 清音入门 · Fork');

    await expectLater(
      ForkRepoUseCase(community, importDecks)(
        repoId: origin.id,
        userId: 'community-test1',
        localTitle: '五十音 · 清音入门 · Fork',
      ),
      throwsA(isA<DeckException>()),
    );

    expect(await community.fetchForkedRepos('community-test1'), isEmpty);
    // 原仓库不受影响，卡片仍在。
    expect((await community.fetchRepoCards(origin.id)), hasLength(1));
  });
}
