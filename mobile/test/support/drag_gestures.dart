import 'package:cardsharp/features/decks/presentation/widgets/deck_drag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 把带 Key 的格子拖到另一个带 Key 的位置（书架 / 文件夹页的拖拽测试共用）。
///
/// 拖动现在是「长按拿起」：先按住超过 `kShelfDragDelay` 让 DragTarget 生效，
/// 再分段移动到目标。一步到位的 `tester.drag` 既不会触发长按，也不会被接住。
Future<void> dragTileTo(WidgetTester tester, String fromKey, String toKey) async {
  final Offset from = tester.getCenter(find.byKey(ValueKey<String>(fromKey)));
  final Offset to = tester.getCenter(find.byKey(ValueKey<String>(toKey)));
  final TestGesture gesture = await tester.startGesture(from);
  await tester.pump(kShelfDragDelay + const Duration(milliseconds: 150));
  await gesture.moveTo(Offset.lerp(from, to, 0.5)!);
  await tester.pump();
  await gesture.moveTo(to);
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}
