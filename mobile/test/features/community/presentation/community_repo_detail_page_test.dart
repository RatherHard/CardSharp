import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/l10n/app_strings.dart';
import 'package:cardsharp/core/storage/app_database.dart';
import 'package:cardsharp/features/cards/data/local_card_repository.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/community_repo_detail_page.dart';
import 'package:cardsharp/features/decks/domain/deck.dart';
import 'package:cardsharp/features/decks/data/local_deck_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_community_repository.dart';

CommunityRepo _repo({
  String id = 'repo-1',
  String authorId = 'community-test1',
  String title = 'N2 核心词汇 · 环境篇',
  int cardCount = 2,
  int version = 1,
  String sourceDeckId = 'local-deck-1',
}) {
  return CommunityRepo(
    id: id,
    authorId: authorId,
    authorName: authorId,
    title: title,
    description: '环境话题的常见词汇。',
    color: '#10B981',
    cardCount: cardCount,
    version: version,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
    sourceDeckId: sourceDeckId,
  );
}

class _Harness {
  _Harness({required this.container, required this.db});

  final ProviderContainer container;
  final AppDatabase db;
}

Future<_Harness> _pumpDetail(
  WidgetTester tester,
  FakeCommunityRepository repository, {
  String repoId = 'repo-1',
  String userId = 'test',
}) async {
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final ProviderContainer container = ProviderContainer(
    overrides: [
      communityRepositoryProvider.overrideWithValue(repository),
      communityUserIdProvider.overrideWithValue(userId),
      deckRepositoryProvider.overrideWithValue(LocalDeckRepository(db)),
      cardRepositoryProvider.overrideWithValue(LocalCardRepository(db)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: CommunityRepoDetailPage(repoId: repoId)),
    ),
  );
  await tester.pumpAndSettle();
  return _Harness(container: container, db: db);
}

void main() {
  testWidgets('详情页渲染标题、作者、简介、收藏与卡片列表', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
      cards: <String, List<CardFields>>{
        'repo-1': <CardFields>[
          const CardFields(plaintext: '環境', ciphertext: 'かんきょう'),
          const CardFields(plaintext: '資源', ciphertext: 'しげん'),
        ],
      },
    );
    await _pumpDetail(tester, repository);

    // AppBar 标题与头部标题都用仓库名，因此出现两处。
    expect(find.text('N2 核心词汇 · 环境篇'), findsNWidgets(2));
    expect(find.text('@community-test1'), findsOneWidget);
    expect(find.text('环境话题的常见词汇。'), findsOneWidget);
    expect(find.text('收藏 0 · 下载 0 · Fork 0'), findsOneWidget);
    expect(find.text('環境'), findsOneWidget);
    expect(find.text('資源'), findsOneWidget);
    // 别人的仓库：收藏 / 下载 / Fork 都可点。
    expect(find.byKey(const ValueKey<String>('community_star_button')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('community_download_button')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('community_fork_button')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('community_push_button')), findsNothing);
  });

  testWidgets('自己的仓库：收藏禁用、只显示推送更新', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(authorId: 'test')],
    );
    await _pumpDetail(tester, repository);

    final FilledButton starButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey<String>('community_star_button')),
    );
    expect(starButton.onPressed, isNull);
    expect(find.byKey(const ValueKey<String>('community_push_button')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('community_download_button')), findsNothing);
    expect(find.byKey(const ValueKey<String>('community_fork_button')), findsNothing);
  });

  testWidgets('点收藏后按钮变「已收藏」，计数 +1', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
    );
    await _pumpDetail(tester, repository);

    await tester.tap(find.byKey(const ValueKey<String>('community_star_button')));
    await tester.pumpAndSettle();

    expect(find.text(AppStringsCommunity.communityDetailStarred), findsOneWidget);
    expect(find.text('收藏 1 · 下载 0 · Fork 0'), findsOneWidget);
    expect((await repository.fetchRepo('repo-1')).starCount, 1);
  });

  testWidgets('下载：二次确认后导入本地书架，并记下载次数', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
      cards: <String, List<CardFields>>{
        'repo-1': <CardFields>[
          const CardFields(plaintext: '環境', ciphertext: 'かんきょう'),
          const CardFields(plaintext: '資源', ciphertext: 'しげん'),
        ],
      },
    );
    final _Harness harness = await _pumpDetail(tester, repository);

    await tester.tap(find.byKey(const ValueKey<String>('community_download_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('community_confirm_ok')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('community_confirm_ok')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(AppStringsCommunity.communityDownloadSuccess),
      ),
      findsOneWidget,
    );
    final LocalDeckRepository decks = LocalDeckRepository(harness.db);
    final page = await decks.fetchDecks(limit: 20);
    expect(page.items, hasLength(1));
    expect(page.items.single.title, 'N2 核心词汇 · 环境篇');
    expect((await repository.fetchRepo('repo-1')).downloadCount, 1);
  });

  testWidgets('推送更新会把本地卡片带上，不会把仓库推空', (WidgetTester tester) async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final LocalDeckRepository decks = LocalDeckRepository(db);
    final LocalCardRepository cards = LocalCardRepository(db);
    final Deck deck = await decks.createDeck(title: '五十音 · 清音入门');
    await cards.addCards(deck.id, <CardFields>[
      const CardFields(plaintext: 'あ', ciphertext: 'ア'),
      const CardFields(plaintext: 'い', ciphertext: 'イ'),
      const CardFields(plaintext: 'う', ciphertext: 'ウ'),
    ]);
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(authorId: 'test', cardCount: 3, sourceDeckId: deck.id)],
    );
    final ProviderContainer container = ProviderContainer(
      overrides: [
        communityRepositoryProvider.overrideWithValue(repository),
        communityUserIdProvider.overrideWithValue('test'),
        deckRepositoryProvider.overrideWithValue(decks),
        cardRepositoryProvider.overrideWithValue(cards),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CommunityRepoDetailPage(repoId: 'repo-1')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('community_push_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('community_confirm_ok')));
    await tester.pumpAndSettle();

    // 回归：详情页没有预加载卡片列表，推送前必须自己取，否则仓库会被推成 0 卡。
    expect(await repository.fetchRepoCards('repo-1'), hasLength(3));
    expect((await repository.fetchRepo('repo-1')).version, 2);
  });

  testWidgets('空仓库显示空卡片提示', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(cardCount: 0)],
    );
    await _pumpDetail(tester, repository);

    expect(find.byKey(const ValueKey<String>('repo_empty_cards')), findsOneWidget);
  });
}
