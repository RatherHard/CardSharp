import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 卡片集详情页右上角「＋」的 Key。
const String kDeckActionsMenuKey = 'deck_actions_menu';

/// 打开详情页右上角「＋」里的动作菜单。
///
/// 导入封面 / 多选 / 社区投放三个动作都收在这个菜单里了，
/// 测试必须先点开菜单再点具体的项，不能再直接找按钮。
Future<void> openDeckActions(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>(kDeckActionsMenuKey)));
  await tester.pumpAndSettle();
}

/// 菜单里的某一项（菜单处于打开状态时才找得到）。
MenuItemButton deckActionItem(WidgetTester tester, String key) =>
    tester.widget<MenuItemButton>(find.byKey(ValueKey<String>(key)));
