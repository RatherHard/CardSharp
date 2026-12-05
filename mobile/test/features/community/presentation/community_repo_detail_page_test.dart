import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/l10n/app_strings.dart';
import 'package:cardsharp/core/storage/app_database.dart';
import 'package:cardsharp/features/cards/data/local_card_repository.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/community/application/community_providers.dart';
import 'package:cardsharp/features/community/domain/community_repo.dart';
import 'package:cardsharp/features/community/presentation/community_repo_detail_page.dart';
import 'package:cardsharp/features/decks/data/local_deck_repository.dart';
import 'package:cardsharp/features/decks/domain/deck.dart';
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
  AppDatabase? database,
}) async {
  final AppDatabase db = database ?? AppDatabase(NativeDatabase.memory());
  if (database == null) addTearDown(db.close);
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
    // 作者行现在带「作者：」前缀且可点（进创作者主页）。
    expect(
      find.text(AppStringsCommunity.communityDetailAuthorLine('community-test1')),
      findsOneWidget,
    );
    expect(find.text('环境话题的常见词汇。'), findsOneWidget);
    expect(find.text('收藏 0 · 下载 0'), findsOneWidget);
    expect(find.text('環境'), findsOneWidget);
    expect(find.text('資源'), findsOneWidget);
    // 别人的仓库：收藏、添加到书架都可点，没有 Fork / 推送。
    expect(find.byKey(const ValueKey<String>('community_star_button')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('community_download_button')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('community_fork_button')), findsNothing);
    expect(find.byKey(const ValueKey<String>('community_push_button')), findsNothing);
  });

  testWidgets('自己的仓库：不显示收藏按钮，副本不在书架时按钮是「取回到书架」', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(authorId: 'test')],
    );
    await _pumpDetail(tester, repository);

    // 维护者 2026-12-05：自己的仓库不显示星标；下载能力保留（本地丢了可以取回）。
    expect(find.byKey(const ValueKey<String>('community_star_button')), findsNothing);
    expect(find.text(AppStringsCommunity.communityOwnRepoLine(1)), findsOneWidget);
    final FilledButton restoreButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey<String>('community_download_button')),
    );
    expect(restoreButton.onPressed, isNotNull);
    expect(find.text(AppStringsCommunity.communityOwnShelfRestore), findsOneWidget);
  });

  testWidgets('自己的仓库内容在书架上时，按钮显示「本地已有这份卡片集」并禁用', (WidgetTester tester) async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final LocalDeckRepository decks = LocalDeckRepository(db);
    final Deck deck = await decks.createDeck(title: 'N2 核心词汇 · 环境篇');
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(authorId: 'test', sourceDeckId: deck.id)],
    );
    await _pumpDetail(tester, repository, database: db);

    final FilledButton addButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey<String>('community_download_button')),
    );
    expect(addButton.onPressed, isNull);
    expect(find.text(AppStringsCommunity.communityOwnShelfPresent), findsOneWidget);
  });

  testWidgets('点收藏后按钮变「已收藏」，计数 +1', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo()],
    );
    await _pumpDetail(tester, repository);

    await tester.tap(find.byKey(const ValueKey<String>('community_star_button')));
    await tester.pumpAndSettle();

    expect(find.text(AppStringsCommunity.communityDetailStarred), findsOneWidget);
    expect(find.text('收藏 1 · 下载 0'), findsOneWidget);
    expect((await repository.fetchRepo('repo-1')).starCount, 1);
  });

  testWidgets('添加到书架：二次确认后导入本地书架，按钮变「已添加到书架」', (WidgetTester tester) async {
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
        matching: find.text(AppStringsCommunity.communityAddToShelfSuccess),
      ),
      findsOneWidget,
    );
    final LocalDeckRepository decks = LocalDeckRepository(harness.db);
    final page = await decks.fetchDecks(limit: 20);
    expect(page.items, hasLength(1));
    expect(page.items.single.title, 'N2 核心词汇 · 环境篇');
    expect((await repository.fetchRepo('repo-1')).downloadCount, 1);
    // 关系表记下落地卡片集后，详情页按钮应变成不可点的「已添加到书架」。
    final FilledButton addButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey<String>('community_download_button')),
    );
    expect(addButton.onPressed, isNull);
    expect(find.text(AppStringsCommunity.communityDetailAddedToShelf), findsWidgets);
  });

  testWidgets('自己的仓库显示上传状态；源卡片集不在书架时提示已删除', (WidgetTester tester) async {
    // 本地卡片集已被删除（书架里没有 local-deck-1）。
    final FakeCommunityRepository missingLocal = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(authorId: 'test')],
    );
    await _pumpDetail(tester, missingLocal);
    expect(find.byKey(const ValueKey<String>('repo_detail_status')), findsOneWidget);
    // 自己的仓库统一说「这是你发布的仓库」，不再区分本地卡片集在不在。
    expect(find.text(AppStringsCommunity.communityOwnRepoLine(1)), findsOneWidget);

    // 源卡片集还在书架：显示已上传版本号。
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final Deck deck = await LocalDeckRepository(db).createDeck(title: 'N2 核心词汇 · 环境篇');
    final FakeCommunityRepository withLocal = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(authorId: 'test', sourceDeckId: deck.id)],
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpDetail(tester, withLocal, database: db);
    expect(find.text(AppStringsCommunity.communityOwnRepoLine(1)), findsOneWidget);
  });

  testWidgets('空仓库显示空卡片提示', (WidgetTester tester) async {
    final FakeCommunityRepository repository = FakeCommunityRepository(
      repos: <CommunityRepo>[_repo(cardCount: 0)],
    );
    await _pumpDetail(tester, repository);

    expect(find.byKey(const ValueKey<String>('repo_empty_cards')), findsOneWidget);
  });
}
