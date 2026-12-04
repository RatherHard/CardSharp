import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/network/page.dart';
import 'package:cardsharp/features/cards/data/fake_card_repository.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/decks/data/fake_deck_repository.dart';
import 'package:cardsharp/features/decks/domain/deck.dart';
import 'package:cardsharp/features/decks/domain/deck_repository.dart';
import 'package:cardsharp/features/decks/domain/trashed_deck.dart';
import 'package:cardsharp/features/folders/domain/folder_repository.dart';
import 'package:cardsharp/features/folders/presentation/folder_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;

import '../../../support/fake_folder_repository.dart';
import '../../../support/drag_gestures.dart';

const FolderSummary _folder = FolderSummary(id: 'f1', name: '考研政治');

/// 文件夹页只认「归属等于我这个文件夹」的卡片集。
List<Deck> _decks() => const <Deck>[
  Deck(id: '1', title: '文件夹里的卡片集', folderId: 'f1'),
  Deck(id: '2', title: '留在首页的卡片集'),
  Deck(id: '3', title: '文件夹里的另一张', folderId: 'f1'),
];

Future<void> _pumpFolderPage(
  WidgetTester tester, {
  FolderRepository? folders,
  DeckRepository? decks,
  Map<String, List<Card>> seedCards = const <String, List<Card>>{},
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final FakeCardRepository cards = FakeCardRepository(seedCards);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cardRepositoryProvider.overrideWithValue(cards),
        deckRepositoryProvider.overrideWithValue(
          decks ?? FakeDeckRepository(_decks(), cards.countFor),
        ),
        folderRepositoryProvider.overrideWithValue(
          folders ?? FakeFolderRepository(<FolderSummary>[_folder]),
        ),
      ],
      child: const MaterialApp(home: FolderPage(folderId: 'f1')),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('只显示这个文件夹里的卡片集', (WidgetTester tester) async {
    await _pumpFolderPage(tester);

    expect(find.text('文件夹里的卡片集'), findsOneWidget);
    expect(find.text('留在首页的卡片集'), findsNothing);
  });

  testWidgets('标题显示文件夹名字', (WidgetTester tester) async {
    await _pumpFolderPage(tester);

    expect(find.widgetWithText(AppBar, '考研政治'), findsOneWidget);
  });

  testWidgets('空文件夹显示空态', (WidgetTester tester) async {
    await _pumpFolderPage(
      tester,
      decks: FakeDeckRepository(const <Deck>[Deck(id: '2', title: '留在首页的卡片集')]),
    );

    expect(find.byKey(const ValueKey<String>('folder_empty_state')), findsOneWidget);
  });

  testWidgets('文件夹已经不存在时给出说明，而不是空白页', (WidgetTester tester) async {
    await _pumpFolderPage(tester, folders: FakeFolderRepository());

    expect(find.byKey(const ValueKey<String>('folder_not_found')), findsOneWidget);
  });

  testWidgets('卡片集加载失败时可重试', (WidgetTester tester) async {
    await _pumpFolderPage(tester, decks: _BrokenDeckRepository());

    expect(find.byKey(const ValueKey<String>('folder_error_state')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('folder_retry_button')), findsOneWidget);
  });

  testWidgets('长按进入编辑态：出现「移动」区与垃圾桶', (WidgetTester tester) async {
    await _pumpFolderPage(tester);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('folder_edit_move_zone')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('folder_edit_trash')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('folder_edit_done')), findsOneWidget);
  });

  testWidgets('拖到「移动」区：弹选择框，选「首页」后归属变回未分类', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(_decks());
    await _pumpFolderPage(tester, decks: repository);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'deck_tile_1', 'folder_edit_move_zone');
    // 拖到投放区后弹选择框，点「首页（未分类）」。
    await tester.tap(find.byKey(const ValueKey<String>('move_target_home')));
    await tester.pumpAndSettle();

    expect(find.text('文件夹里的卡片集'), findsNothing);
    final Deck moved = (await repository.fetchDecks(limit: 100)).items
        .firstWhere((Deck deck) => deck.id == '1');
    expect(moved.folderId, isNull);
  });

  testWidgets('在「移动」选择框里选另一个文件夹：整批搬过去', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(_decks());
    await _pumpFolderPage(
      tester,
      decks: repository,
      folders: FakeFolderRepository(<FolderSummary>[
        const FolderSummary(id: 'f1', name: '考研政治'),
        const FolderSummary(id: 'f2', name: '英语'),
      ]),
    );

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    // 进入编辑态后点一下才是选中；再点第二张凑成一批。
    await tester.tap(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_tile_3')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'deck_tile_1', 'folder_edit_move_zone');
    await tester.tap(find.byKey(const ValueKey<String>('move_target_f2')));
    await tester.pumpAndSettle();

    final Map<String, String?> folderOf = <String, String?>{
      for (final Deck deck in (await repository.fetchDecks(limit: 100)).items)
        deck.id: deck.folderId,
    };
    expect(folderOf['1'], 'f2');
    expect(folderOf['3'], 'f2');
  });

  testWidgets('开始搜索就退出编辑态：清空关键词后投放区不再出现', (WidgetTester tester) async {
    await _pumpFolderPage(tester);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('folder_edit_move_zone')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey<String>('folder_search_field')), '线粒体');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('folder_search_clear')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('folder_edit_move_zone')), findsNothing);
  });

  testWidgets('文件夹内搜索：命中本文件夹的卡片集与卡片', (WidgetTester tester) async {
    await _pumpFolderPage(
      tester,
      seedCards: <String, List<Card>>{
        '1': <Card>[
          const Card(
            id: 'c1',
            deckId: '1',
            fields: CardFields(plaintext: '线粒体的功能是什么？', ciphertext: '产生 ATP'),
          ),
        ],
      },
    );

    await tester.enterText(find.byKey(const ValueKey<String>('folder_search_field')), 'ATP');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('folder_search_results')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('search_section_cards')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('search_card_c1')), findsOneWidget);
  });

  testWidgets('文件夹内换位：顺序按落点变化', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(_decks());
    await _pumpFolderPage(tester, decks: repository);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_3')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'deck_tile_3', 'deck_tile_1');

    final List<String> ids = (await repository.fetchDecks(limit: 100)).items
        .map((Deck deck) => deck.id)
        .toList();
    expect(ids.take(2).toList(), <String>['3', '1']);
  });
}

class _BrokenDeckRepository implements DeckRepository {
  @override
  Future<PagedResult<Deck>> fetchDecks({String? cursor, int limit = 20}) async =>
      throw StateError('boom');

  @override
  Future<Deck> createDeck({
    required String title,
    String cardType = 'memory',
    Map<String, dynamic> config = const <String, dynamic>{},
    String? sourceKey,
  }) async => throw StateError('boom');

  @override
  Future<Deck> updateDeck(String id, {String? title, String? description, String? color}) async =>
      throw StateError('boom');

  @override
  Future<Deck> overwriteDeck(
    String id, {
    required String title,
    required String description,
    required String color,
    required String cardType,
    required Map<String, dynamic> config,
  }) async => throw StateError('boom');

  @override
  Future<Deck?> findVisibleDeckBySourceKey(String sourceKey) async => throw StateError('boom');

  @override
  Future<bool> hasTrashedDeckWithSourceKey(String sourceKey) async => throw StateError('boom');

  @override
  Future<void> deleteDeck(String id) async => throw StateError('boom');

  @override
  Future<List<TrashedDeck>> fetchTrashedDecks() async => throw StateError('boom');

  @override
  Future<void> restoreDeck(String id) async => throw StateError('boom');

  @override
  Future<void> purgeDeck(String id) async => throw StateError('boom');

  @override
  Future<void> saveDeckOrder(List<String> orderedIds) async => throw StateError('boom');

  @override
  Future<void> moveDeckToFolder(String deckId, String? folderId) async => throw StateError('boom');
}
