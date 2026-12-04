import 'package:cardsharp/core/di/repository_providers.dart';
import 'package:cardsharp/core/theme/app_theme.dart';
import 'package:cardsharp/features/cards/data/fake_card_repository.dart';
import 'package:cardsharp/features/cards/domain/card.dart';
import 'package:cardsharp/features/decks/data/fake_deck_repository.dart';
import 'package:cardsharp/features/decks/domain/deck.dart';
import 'package:cardsharp/features/decks/presentation/deck_detail_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;

import '../../../support/deck_actions.dart';

Future<void> _pumpDetail(
  WidgetTester tester, {
  required Deck deck,
  List<Card> cards = const <Card>[],
  List<Deck> siblings = const <Deck>[],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      // Riverpod 3 未导出 Override 类型，交给类型推断。
      overrides: [
        deckRepositoryProvider.overrideWithValue(FakeDeckRepository(<Deck>[deck, ...siblings])),
        cardRepositoryProvider.overrideWithValue(
          FakeCardRepository(<String, List<Card>>{deck.id: cards}),
        ),
      ],
      // 用真实主题：否则「主题里的按钮 minimumSize 导致 Row 内无限宽」这类问题测不出来。
      child: MaterialApp(
        theme: AppTheme.light,
        home: DeckDetailPage(deckId: deck.id),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Card _card(String id, String plaintext, String ciphertext, int order) {
  return Card(
    id: id,
    deckId: '1',
    sortOrder: order,
    fields: CardFields(plaintext: plaintext, ciphertext: ciphertext),
  );
}

void main() {
  const Deck deckWithDescription = Deck(
    id: '1',
    title: '生物学基础',
    description: '细胞结构与代谢',
    color: '#FF0000',
  );

  testWidgets('显示卡片集名称、简介与封面', (WidgetTester tester) async {
    await _pumpDetail(tester, deck: deckWithDescription);

    expect(find.byKey(const ValueKey<String>('deck_detail_title')), findsOneWidget);
    expect(find.text('生物学基础'), findsWidgets);
    expect(find.text('细胞结构与代谢'), findsOneWidget);
    expect(find.text('0 张卡片'), findsOneWidget);
  });

  testWidgets('简介为空时显示灰色占位「添加简介」', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: const Deck(id: '1', title: '空简介'),
    );

    expect(find.byKey(const ValueKey<String>('deck_detail_description')), findsOneWidget);
    expect(find.text('添加简介'), findsOneWidget);
  });

  testWidgets('长按占位可以新增简介', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: const Deck(id: '1', title: '空简介'),
    );

    await tester.longPress(find.byKey(const ValueKey<String>('deck_detail_description')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('deck_edit_description_field')),
      '新写的简介',
    );
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('新写的简介'), findsOneWidget);
    expect(find.text('添加简介'), findsNothing);
  });

  testWidgets('没有卡片时显示空态', (WidgetTester tester) async {
    await _pumpDetail(tester, deck: deckWithDescription);

    expect(find.byKey(const ValueKey<String>('deck_detail_no_cards')), findsOneWidget);
  });

  testWidgets('有卡片时按顺序显示序号与卡片名，暗文不显示', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: deckWithDescription,
      cards: <Card>[_card('c1', '奶蛙', '绿眼睛和浅色的肚皮', 0), _card('c2', '奶蛋', '圆润的黄色蛋形角色', 1)],
    );

    // 每张卡是一个独立的圆角长条，序号和卡片名都在条内。
    expect(find.byKey(const ValueKey<String>('deck_card_bar_c1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('deck_card_bar_c2')), findsOneWidget);
    expect(find.text('奶蛙'), findsOneWidget);
    expect(find.text('奶蛋'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    // 列表不展示暗文内容，避免剧透答案。
    expect(find.text('绿眼睛和浅色的肚皮'), findsNothing);
    expect(find.text('圆润的黄色蛋形角色'), findsNothing);
  });

  testWidgets('运行按钮存在', (WidgetTester tester) async {
    await _pumpDetail(tester, deck: deckWithDescription);

    expect(find.byKey(const ValueKey<String>('deck_run_button')), findsOneWidget);
  });

  testWidgets('长按名称进入原地编辑，回车后标题更新', (WidgetTester tester) async {
    await _pumpDetail(tester, deck: deckWithDescription);

    await tester.longPress(find.byKey(const ValueKey<String>('deck_detail_title')));
    await tester.pumpAndSettle();

    // 原地出现输入框，而不是弹窗。
    final Finder field = find.byKey(const ValueKey<String>('deck_edit_name_field'));
    expect(field, findsOneWidget);

    await tester.enterText(field, '改过的名字');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('改过的名字'), findsWidgets);
  });

  testWidgets('改名撞上别的卡片集：提示重名，标题保持原样', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: deckWithDescription,
      siblings: const <Deck>[Deck(id: '2', title: '别人的卡片集')],
    );

    await tester.longPress(find.byKey(const ValueKey<String>('deck_detail_title')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey<String>('deck_edit_name_field')), '别人的卡片集');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('书架里已有同名卡片集，换一个名字吧'), findsOneWidget);
    expect(find.text('生物学基础'), findsWidgets);
  });

  testWidgets('卡片编辑框里的序号从 1 开始', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: deckWithDescription,
      cards: <Card>[_card('c1', '第一张', '答案', 0)],
    );

    await tester.longPress(find.byKey(const ValueKey<String>('deck_card_c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('card_action_edit')));
    await tester.pumpAndSettle();

    final TextField orderField = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('card_edit_order')),
    );
    expect(orderField.controller?.text, '1');
  });

  testWidgets('长按卡片弹出操作，选删除并确认后卡片消失', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: deckWithDescription,
      cards: <Card>[_card('c1', '会被删掉的卡片', '答案', 0)],
    );

    await tester.longPress(find.byKey(const ValueKey<String>('deck_card_c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('card_action_delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('card_delete_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('会被删掉的卡片'), findsNothing);
  });

  testWidgets('多选模式批量删除', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: deckWithDescription,
      cards: <Card>[_card('c1', '第一张卡片', '答案一', 0), _card('c2', '第二张卡片', '答案二', 1)],
    );

    // 多选入口收在右上角「＋」菜单里。
    await openDeckActions(tester);
    await tester.tap(find.byKey(const ValueKey<String>('deck_action_multi')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('deck_card_c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('multi_select_delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('batch_delete_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('第一张卡片'), findsNothing);
    expect(find.text('第二张卡片'), findsOneWidget);
  });

  testWidgets('没有卡片时多选入口不可点', (WidgetTester tester) async {
    await _pumpDetail(tester, deck: deckWithDescription);

    await openDeckActions(tester);
    final MenuItemButton multi = tester.widget<MenuItemButton>(
      find.byKey(const ValueKey<String>('deck_action_multi')),
    );
    expect(multi.onPressed, isNull);
  });

  testWidgets('本集搜索：明文命中后出现结果项', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: deckWithDescription,
      cards: <Card>[_card('c1', '线粒体的功能是什么？', '产生 ATP', 0), _card('c2', '细胞膜的骨架是什么？', '磷脂双分子层', 1)],
    );

    await tester.enterText(find.byKey(const ValueKey<String>('deck_search_field')), '线粒体');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('search_card_c1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('search_card_c2')), findsNothing);
  });

  testWidgets('本集搜索：暗文命中也能搜到', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: deckWithDescription,
      cards: <Card>[_card('c1', '线粒体的功能是什么？', '产生 ATP', 0), _card('c2', '细胞膜的骨架是什么？', '磷脂双分子层', 1)],
    );

    await tester.enterText(find.byKey(const ValueKey<String>('deck_search_field')), '磷脂');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('search_card_c2')), findsOneWidget);
    expect(find.text('暗文命中'), findsOneWidget);
  });

  testWidgets('本集搜索：无命中时显示搜索空态', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: deckWithDescription,
      cards: <Card>[_card('c1', '线粒体的功能是什么？', '产生 ATP', 0)],
    );

    await tester.enterText(find.byKey(const ValueKey<String>('deck_search_field')), '不存在的词');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('search_empty_state')), findsOneWidget);
  });

  testWidgets('超长名称与简介默认折叠，点箭头展开后显示完整', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: const Deck(
        id: '1',
        title: '这是一个非常非常长的卡片集名称用来验证折叠与展开行为',
        description:
            '这是一段同样很长的简介，用来确认用户点一下箭头就能读完，再点一下可以折叠回两行显示。'
            '为了确保在测试视口里真的超过两行，这里再多写一些内容，'
            '让文本长度足够触发溢出判断，否则箭头不会出现，测试也就测不到展开逻辑。',
      ),
    );

    // 默认折叠：名称 1 行、简介 2 行，且都出现展开箭头。
    expect(
      tester.widget<Text>(find.byKey(const ValueKey<String>('deck_detail_title'))).maxLines,
      1,
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey<String>('deck_detail_description'))).maxLines,
      2,
    );
    expect(find.byKey(const ValueKey<String>('deck_title_toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('deck_description_toggle')), findsOneWidget);

    // 展开名称：不再限制行数。
    await tester.tap(find.byKey(const ValueKey<String>('deck_title_toggle')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey<String>('deck_detail_title'))).maxLines,
      isNull,
    );

    // 再点一次折叠回去。
    await tester.tap(find.byKey(const ValueKey<String>('deck_title_toggle')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey<String>('deck_detail_title'))).maxLines,
      1,
    );
  });

  testWidgets('短名称不显示展开箭头', (WidgetTester tester) async {
    await _pumpDetail(
      tester,
      deck: const Deck(id: '1', title: '短名'),
    );

    expect(find.byKey(const ValueKey<String>('deck_title_toggle')), findsNothing);
  });

  testWidgets('窄屏 360dp + 长标题：右上角「＋」不撑破 AppBar', (WidgetTester tester) async {
    // 真机宽度按 360dp 算是本项目的下限；三个动作收进「＋」之后这里只剩一个图标。
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await _pumpDetail(
      tester,
      deck: const Deck(id: '1', title: '一个很长很长的卡片集标题用来挤压导航栏'),
    );

    expect(find.byKey(const ValueKey<String>('deck_actions_menu')), findsOneWidget);
    // 菜单打开后也不该溢出。
    await openDeckActions(tester);
    expect(find.byKey(const ValueKey<String>('deck_action_multi')), findsOneWidget);
    // 溢出会以 FlutterError 形式挂在测试上，这里显式取出并断言没有。
    expect(tester.takeException(), isNull);
  });
}
