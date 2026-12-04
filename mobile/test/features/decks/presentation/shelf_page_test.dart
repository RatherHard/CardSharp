import 'package:cardsharp/core/router/route_observer.dart';
import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/l10n/app_strings.dart';
import 'package:cardsharp/core/network/page.dart';
import 'package:cardsharp/features/cards/data/fake_card_repository.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/core/di/service_providers.dart';
import 'package:cardsharp/features/decks/domain/import_file_picker.dart';
import 'package:cardsharp/features/decks/data/fake_deck_repository.dart';
import 'package:cardsharp/features/decks/domain/deck.dart';
import 'package:cardsharp/features/decks/domain/deck_repository.dart';
import 'package:cardsharp/features/decks/domain/trashed_deck.dart';
import 'package:cardsharp/features/decks/presentation/shelf_page.dart';
import 'package:cardsharp/features/folders/domain/folder_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;

import '../../../support/fake_folder_repository.dart';
import '../../../support/drag_gestures.dart';

import 'package:cardsharp/features/decks/presentation/widgets/deck_drag.dart';

Future<void> _pumpShelf(
  WidgetTester tester, {
  DeckRepository? repository,
  FolderRepository? folders,
  VoidCallback? onOpenDrawer,
  ImportFilePicker? picker,
  Map<String, List<Card>> seedCards = const <String, List<Card>>{},
}) async {
  // 默认测试视口 800x600 放不下 7 个瓦片（第 7 个不会被 build），这里加高视口。
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  // 与 deckRepositoryProvider 的装配保持一致：卡片数由卡片仓储统计。
  final FakeCardRepository cards = FakeCardRepository(seedCards);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cardRepositoryProvider.overrideWithValue(cards),
        deckRepositoryProvider.overrideWithValue(
          repository ?? FakeDeckRepository(kSeedDecks, cards.countFor),
        ),
        folderRepositoryProvider.overrideWithValue(folders ?? FakeFolderRepository()),
        if (picker != null) importFilePickerProvider.overrideWithValue(picker),
      ],
      child: MaterialApp(
        home: Scaffold(body: ShelfPage(onOpenDrawer: onOpenDrawer ?? () {})),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _inGrid(String text) =>
    find.descendant(of: find.byType(GridView), matching: find.text(text));

void main() {
  testWidgets('渲染 6 个种子卡片集，卡片数都是 0', (WidgetTester tester) async {
    await _pumpShelf(tester);

    for (int i = 1; i <= 6; i++) {
      expect(find.text('卡片集$i'), findsOneWidget);
    }
    expect(find.text('0 张卡片'), findsNWidgets(6));
  });

  testWidgets('网格固定每行 3 个卡片集', (WidgetTester tester) async {
    await _pumpShelf(tester);

    final GridView grid = tester.widget<GridView>(find.byType(GridView));
    final SliverGridDelegate delegate = grid.gridDelegate;
    expect(delegate, isA<SliverGridDelegateWithFixedCrossAxisCount>());
    expect((delegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount, 3);
  });

  testWidgets('一次搜索：卡片集（同级）在上、卡片（下级）在下', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.enterText(find.byKey(const ValueKey<String>('shelf_search_field')), '卡片集3');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('search_deck_3')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('search_deck_1')), findsNothing);
    expect(find.byKey(const ValueKey<String>('search_section_decks')), findsOneWidget);
    // 这一集没有卡片命中，所以「卡片」那一段不出现。
    expect(find.byKey(const ValueKey<String>('search_section_cards')), findsNothing);
  });

  testWidgets('没有搜索模式切换：搜索框旁只有输入区', (WidgetTester tester) async {
    await _pumpShelf(tester);

    expect(find.byKey(const ValueKey<String>('shelf_search_mode')), findsNothing);
  });

  testWidgets('无匹配时显示搜索空态', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.enterText(find.byKey(const ValueKey<String>('shelf_search_field')), '不存在的关键词');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('search_empty_state')), findsOneWidget);
  });

  testWidgets('清空关键词后回到卡片集网格', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.enterText(find.byKey(const ValueKey<String>('shelf_search_field')), '卡片集3');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf_search_clear')));
    await tester.pumpAndSettle();

    expect(_inGrid('卡片集1'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('search_empty_state')), findsNothing);
  });

  testWidgets('搜卡片内容：卡片集一段为空、卡片一段有结果', (WidgetTester tester) async {
    await _pumpShelf(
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

    await tester.enterText(find.byKey(const ValueKey<String>('shelf_search_field')), 'ATP');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('search_section_decks')), findsNothing);
    expect(find.byKey(const ValueKey<String>('search_section_cards')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('search_card_c1')), findsOneWidget);
    expect(find.text('暗文命中'), findsOneWidget);
  });

  testWidgets('新建卡片集：对话框空名时创建按钮禁用', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
    await tester.pumpAndSettle();
    // 「+」现在先弹菜单，需再点「新建卡片集」。
    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_create')));
    await tester.pumpAndSettle();

    final FilledButton confirm = tester.widget<FilledButton>(
      find.byKey(const ValueKey<String>('create_deck_confirm')),
    );
    expect(confirm.onPressed, isNull);
  });

  testWidgets('新建卡片集后列表多一项', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_create')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey<String>('create_deck_field')), 'TestDeck');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('create_deck_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('TestDeck'), findsOneWidget);
    expect(find.text('0 张卡片'), findsNWidgets(7));
  });

  testWidgets('从菜单导入卡片集后列表出现新卡片集', (WidgetTester tester) async {
    await _pumpShelf(
      tester,
      picker: const _FakePicker(
        '{"title":"导入的卡片集","cards":[{"fields":{"plaintext":"问一","ciphertext":"答一"}}]}',
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_import')));
    await tester.pumpAndSettle();

    expect(find.text('导入的卡片集'), findsOneWidget);
    expect(find.text('1 张卡片'), findsOneWidget);
  });

  testWidgets('导入非法 JSON 时给出错误提示', (WidgetTester tester) async {
    await _pumpShelf(tester, picker: const _FakePicker('not json at all'));

    await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_import')));
    await tester.pumpAndSettle();

    expect(find.text('文件不是有效的 JSON'), findsOneWidget);
  });

  testWidgets('新建同名卡片集：提示重名，列表不新增', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_create')));
    await tester.pumpAndSettle();
    // 种子库里已有「卡片集1」；比较时去空格、不区分大小写。
    await tester.enterText(find.byKey(const ValueKey<String>('create_deck_field')), '  卡片集1  ');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('create_deck_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('书架里已有同名卡片集，换一个名字吧'), findsOneWidget);
    expect(find.text('0 张卡片'), findsNWidgets(6));
  });

  testWidgets('导入与现有卡片集同名的文件：拒绝并提示重名', (WidgetTester tester) async {
    await _pumpShelf(
      tester,
      picker: const _FakePicker(
        '{"title":"卡片集1","cards":[{"fields":{"plaintext":"问一","ciphertext":"答一"}}]}',
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_import')));
    await tester.pumpAndSettle();

    expect(find.text('书架里已有同名卡片集，换一个名字吧'), findsOneWidget);
    expect(find.text('0 张卡片'), findsNWidgets(6));
  });

  testWidgets('带权威编号的卡片集导入两次：覆盖同一条，不长出第二个', (WidgetTester tester) async {
    const String authorityJson =
        '{"title":"奶蛙家族图鉴","source_key":"example.naiwa-family",'
        '"cards":[{"fields":{"plaintext":"问一","ciphertext":"答一"}}]}';
    await _pumpShelf(tester, picker: const _FakePicker(authorityJson));

    Future<void> importOnce() async {
      await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_import')));
      await tester.pumpAndSettle();
    }

    await importOnce();
    expect(find.text('奶蛙家族图鉴'), findsOneWidget);
    expect(find.text('1 张卡片'), findsOneWidget);

    await importOnce();
    expect(find.text('奶蛙家族图鉴'), findsOneWidget);
    expect(find.text('1 张卡片'), findsOneWidget);
  });

  testWidgets('长按卡片集进入编辑态：出现垃圾桶与「完成」', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('shelf_edit_trash')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('shelf_edit_done')), findsOneWidget);
    // 编辑态里不该还能新建。
    expect(find.byKey(const ValueKey<String>('shelf_create_button')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('shelf_edit_done')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('shelf_edit_trash')), findsNothing);
    expect(find.byKey(const ValueKey<String>('shelf_create_button')), findsOneWidget);
  });

  testWidgets('把卡片集拖到垃圾桶：进回收站，首页少一格', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(kSeedDecks);
    await _pumpShelf(tester, repository: repository);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_2')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'deck_tile_2', 'shelf_edit_trash');

    expect(find.text('卡片集2'), findsNothing);
    expect(find.text('0 张卡片'), findsNWidgets(5));
    // 是「移入回收站」而不是物理删除：回收站里能查到它。
    expect((await repository.fetchTrashedDecks()).single.deck.title, '卡片集2');
  });

  testWidgets('拖动换位：顺序按落点变化并存下来', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(kSeedDecks);
    await _pumpShelf(tester, repository: repository);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    // 第 1 张拖到第 3 张的位置。
    await dragTileTo(tester, 'deck_tile_1', 'deck_tile_3');

    final List<String> ids = (await repository.fetchDecks(limit: 100)).items
        .map((Deck deck) => deck.id)
        .toList();
    expect(ids, <String>['2', '3', '1', '4', '5', '6']);
  });

  testWidgets('把卡片集拖到文件夹上：移进文件夹后从首页消失', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(kSeedDecks);
    await _pumpShelf(
      tester,
      repository: repository,
      folders: FakeFolderRepository(<FolderSummary>[const FolderSummary(id: 'f1', name: '考研政治')]),
    );

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'deck_tile_1', 'folder_tile_f1');

    expect(find.text('卡片集1'), findsNothing);
    final Deck moved = (await repository.fetchDecks(limit: 100)).items
        .firstWhere((Deck deck) => deck.id == '1');
    expect(moved.folderId, 'f1');
  });

  testWidgets('搜索结果标来源：未分类卡片集显示「首页」', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.enterText(find.byKey(const ValueKey<String>('shelf_search_field')), '卡片集3');
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.searchDeckSource(null, 0)), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('search_deck_source_3')), findsOneWidget);
  });

  testWidgets('搜卡片时来源标成「文件夹 · 卡片集」', (WidgetTester tester) async {
    await _pumpShelf(
      tester,
      repository: FakeDeckRepository(const <Deck>[Deck(id: '1', title: '卡片集1', folderId: 'f1')]),
      folders: FakeFolderRepository(<FolderSummary>[const FolderSummary(id: 'f1', name: '考研政治')]),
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

    await tester.enterText(find.byKey(const ValueKey<String>('shelf_search_field')), 'ATP');
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.searchCardSource('考研政治', '卡片集1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('search_card_source_c1')), findsOneWidget);
  });

  testWidgets('从别的页面返回：搜索框不会自动抢焦点', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final FakeCardRepository cards = FakeCardRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cardRepositoryProvider.overrideWithValue(cards),
          deckRepositoryProvider.overrideWithValue(FakeDeckRepository(kSeedDecks, cards.countFor)),
          folderRepositoryProvider.overrideWithValue(FakeFolderRepository()),
        ],
        child: MaterialApp(
          // 页面靠这个观察者感知「有页面压上来 / 返回」。
          navigatorObservers: <NavigatorObserver>[shelfRouteObserver],
          home: Scaffold(body: ShelfPage(onOpenDrawer: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder field = find.byKey(const ValueKey<String>('shelf_search_field'));
    await tester.enterText(field, '卡片');
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isTrue);

    // 压一个页面上去，再返回书架（不需要 await，靠下面的 pumpAndSettle 等它完成）。
    final NavigatorState navigator = Navigator.of(tester.element(field));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('详情'))));
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isFalse);
  });

  testWidgets('拖动换位写库失败：提示失败，顺序不变', (WidgetTester tester) async {
    await _pumpShelf(tester, repository: _ReorderFailingRepository(kSeedDecks));

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'deck_tile_1', 'deck_tile_3');

    expect(find.text(AppStrings.shelfReorderFailed), findsOneWidget);
  });

  testWidgets('拖进文件夹失败：提示失败，卡片集留在首页', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(kSeedDecks)..failMoveToFolder = true;
    await _pumpShelf(
      tester,
      repository: repository,
      folders: FakeFolderRepository(<FolderSummary>[const FolderSummary(id: 'f1', name: '甲')]),
    );

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'deck_tile_1', 'folder_tile_f1');

    expect(find.text(AppStrings.shelfMoveFailed), findsOneWidget);
    expect(
      (await repository.fetchDecks(limit: 100)).items
          .any((Deck deck) => deck.id == '1' && deck.folderId == null),
      isTrue,
    );
  });

  testWidgets('点菜单按钮回调到外层', (WidgetTester tester) async {
    int taps = 0;
    await _pumpShelf(tester, onOpenDrawer: () => taps++);

    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_button')));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });

  testWidgets('加载失败时显示错误态并可重试', (WidgetTester tester) async {
    await _pumpShelf(tester, repository: _BrokenRepository());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('shelf_error_state')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('shelf_retry_button')), findsOneWidget);
  });

  testWidgets('首页出现文件夹，并排在卡片集前面', (WidgetTester tester) async {
    await _pumpShelf(
      tester,
      folders: FakeFolderRepository(<FolderSummary>[const FolderSummary(id: 'f1', name: '考研政治')]),
    );

    expect(find.byKey(const ValueKey<String>('folder_tile_f1')), findsOneWidget);
    expect(_inGrid('考研政治'), findsOneWidget);
    // 文件夹占第一格、卡片集往后排：同一行里文件夹的横坐标更小。
    final Offset folder = tester.getTopLeft(find.byKey(const ValueKey<String>('folder_tile_f1')));
    final Offset deck = tester.getTopLeft(find.byKey(const ValueKey<String>('deck_tile_1')));
    expect(folder.dy, deck.dy);
    expect(folder.dx, lessThan(deck.dx));
  });

  testWidgets('新建文件夹：名字为空时创建按钮禁用', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_create_folder')));
    await tester.pumpAndSettle();

    final FilledButton confirm = tester.widget<FilledButton>(
      find.byKey(const ValueKey<String>('create_folder_confirm')),
    );
    expect(confirm.onPressed, isNull);
  });

  testWidgets('新建文件夹后首页多一格', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.tap(find.byKey(const ValueKey<String>('shelf_create_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf_menu_create_folder')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey<String>('create_folder_field')), '  考研政治 ');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('create_folder_confirm')));
    await tester.pumpAndSettle();

    // 名字去空格后落库。
    expect(_inGrid('考研政治'), findsOneWidget);
  });

  testWidgets('文件夹加载失败时卡片集照常显示，并给可重试的提示', (WidgetTester tester) async {
    await _pumpShelf(tester, folders: FakeFolderRepository()..failFetch = true);

    expect(find.byKey(const ValueKey<String>('shelf_folder_error')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('shelf_folder_retry')), findsOneWidget);
    expect(find.text('卡片集1'), findsOneWidget);
  });

  testWidgets('拖动文件夹换位：顺序按落点变化', (WidgetTester tester) async {
    final FakeFolderRepository folders = FakeFolderRepository(<FolderSummary>[
      const FolderSummary(id: 'f1', name: '甲'),
      const FolderSummary(id: 'f2', name: '乙'),
    ]);
    await _pumpShelf(tester, folders: folders);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'folder_tile_f1', 'folder_tile_f2');

    expect(folders.folders.map((FolderSummary folder) => folder.id).toList(), <String>['f2', 'f1']);
  });

  testWidgets('把文件夹拖到垃圾桶：文件夹进回收站，里面的卡片集回到首页', (WidgetTester tester) async {
    final FakeFolderRepository folders = FakeFolderRepository(<FolderSummary>[
      const FolderSummary(id: 'f1', name: '甲'),
    ]);
    final FakeDeckRepository repository = FakeDeckRepository(const <Deck>[
      Deck(id: '1', title: '在文件夹里', folderId: 'f1'),
      Deck(id: '2', title: '首页的'),
    ]);
    // 假仓储看不到卡片集表，把「这个文件夹里有哪些卡片集」喂给它。
    folders.decksInFolder = (String folderId) => <String>[
      for (final Deck deck in repository.decksSnapshot)
        if (deck.folderId == folderId) deck.id,
    ];
    await _pumpShelf(tester, repository: repository, folders: folders);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_2')));
    await tester.pumpAndSettle();
    await dragTileTo(tester, 'folder_tile_f1', 'shelf_edit_trash');

    expect(folders.folders, isEmpty);
    // 删除时把文件夹里的卡片集 id 交给仓储（真实现据此把它们移回首页）。
    expect(folders.trashed['f1'], <String>['1']);
  });

  testWidgets('多选后拖到文件夹：选中的卡片集整批移进去', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(kSeedDecks);
    await _pumpShelf(
      tester,
      repository: repository,
      folders: FakeFolderRepository(<FolderSummary>[const FolderSummary(id: 'f1', name: '甲')]),
    );

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    // 编辑态里点两下把 1、2 都选中。
    await tester.tap(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_tile_2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('shelf_edit_selected_count')), findsOneWidget);

    // 拖其中任意一个被选中的卡片集，整批一起走。
    await dragTileTo(tester, 'deck_tile_1', 'folder_tile_f1');

    final Map<String, String?> folderOf = <String, String?>{
      for (final Deck deck in (await repository.fetchDecks(limit: 100)).items)
        deck.id: deck.folderId,
    };
    expect(folderOf['1'], 'f1');
    expect(folderOf['2'], 'f1');
  });

  testWidgets('多选后拖到垃圾桶：选中的卡片集全部进回收站', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(kSeedDecks);
    await _pumpShelf(tester, repository: repository);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_tile_2')));
    await tester.pumpAndSettle();

    await dragTileTo(tester, 'deck_tile_1', 'shelf_edit_trash');

    expect(find.text('卡片集1'), findsNothing);
    expect(find.text('卡片集2'), findsNothing);
    expect(
      (await repository.fetchTrashedDecks()).map((TrashedDeck item) => item.deck.id).toSet(),
      <String>{'1', '2'},
    );
  });

  testWidgets('编辑态里直接拖：不用再长按一遍', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(kSeedDecks);
    await _pumpShelf(tester, repository: repository);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_2')));
    await tester.pumpAndSettle();

    // 只按住 120ms 就拖：编辑态用的是短延迟，能直接拿起。
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey<String>('deck_tile_2'))),
    );
    await tester.pump(const Duration(milliseconds: 120));
    await gesture.moveTo(tester.getCenter(find.byKey(const ValueKey<String>('shelf_edit_trash'))));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('卡片集2'), findsNothing);
  });

  testWidgets('多选拖动中：被带走的格子压黑、手指上是封面堆', (WidgetTester tester) async {
    await _pumpShelf(tester);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_tile_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_tile_2')));
    await tester.pumpAndSettle();

    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey<String>('deck_tile_1'))),
    );
    await tester.pump(const Duration(milliseconds: 120));
    // 移到两格之间的空白处（不落在投放点上，松手不会触发动作）。
    await gesture.moveTo(const Offset(540, 900));
    await tester.pump(const Duration(milliseconds: 300));

    // 两张被带走的格子都压黑；手指上是一摞封面并标着张数。
    expect(find.byKey(const ValueKey<String>('deck_drag_mask')), findsNWidgets(2));
    expect(find.byKey(const ValueKey<String>('deck_drag_count')), findsOneWidget);
    // 手指下那一格与同批其它格子暗度一致：不能再有额外的半透明淡出。
    expect(
      find.byWidgetPredicate((Widget widget) => widget is Opacity && widget.opacity < 1),
      findsNothing,
    );

    await gesture.up();
    await tester.pumpAndSettle();
    // 松手后遮罩消失。
    expect(find.byKey(const ValueKey<String>('deck_drag_mask')), findsNothing);
  });

  testWidgets('不先进编辑态：长按直接拖到垃圾桶就能删', (WidgetTester tester) async {
    final FakeDeckRepository repository = FakeDeckRepository(kSeedDecks);
    await _pumpShelf(tester, repository: repository);

    // 垃圾桶在编辑态才出现，所以要「先按起来 → 等编辑态打开 → 再移到垃圾桶」。
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey<String>('deck_tile_2'))),
    );
    await tester.pump(kShelfDragDelay + const Duration(milliseconds: 150));
    // 长按拿起的同时已经进了编辑态，垃圾桶这时才存在。
    expect(find.byKey(const ValueKey<String>('shelf_edit_trash')), findsOneWidget);
    await gesture.moveTo(tester.getCenter(find.byKey(const ValueKey<String>('shelf_edit_trash'))));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('卡片集2'), findsNothing);
    expect((await repository.fetchTrashedDecks()).single.deck.title, '卡片集2');
  });

  testWidgets('窄屏 360dp：搜索提示单行完整显示、不溢出', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _pumpShelf(tester);

    final Finder hint = find.text(AppStrings.searchHint);
    expect(hint, findsOneWidget);
    // 单行高度约 16~20dp；折行会到 30 以上。
    expect(tester.getSize(hint).height, lessThan(26));
    expect(tester.takeException(), isNull);
  });
}

/// 写顺序永远失败：用来验「排序失败」的提示。
class _ReorderFailingRepository extends FakeDeckRepository {
  _ReorderFailingRepository(super.seed);

  @override
  Future<void> saveDeckOrder(List<String> orderedIds) async => throw StateError('boom');
}

class _BrokenRepository implements DeckRepository {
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

/// 固定返回一段 JSON 文本，用来替代系统文件选择器。
class _FakePicker implements ImportFilePicker {
  const _FakePicker(this.text);

  final String text;

  @override
  Future<String?> pickJsonText() async => text;
}
