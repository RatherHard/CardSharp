import 'package:cardsharp/features/community/presentation/widgets/community_search_ball.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 搜索占位悬浮球：可拖动、位置按比例落盘、点按（拖动距离小）触发回调。
void main() {
  const double width = 400;
  const double height = 800;

  Future<int Function()> pumpBall(WidgetTester tester, {required Size bounds}) async {
    tester.view.physicalSize = Size(bounds.width, bounds.height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunitySearchBall(bounds: bounds, onTap: () => taps++),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return () => taps;
  }

  testWidgets('默认停在右下角，点按触发提示回调', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final int Function() taps = await pumpBall(tester, bounds: const Size(width, height));

    final Offset position = tester.getTopLeft(
      find.byKey(const ValueKey<String>('community_search_ball')),
    );
    expect(position.dx, closeTo((width - 56) * 0.9, 0.5));
    expect(position.dy, closeTo((height - 56) * 0.85, 0.5));

    await tester.tap(find.byKey(const ValueKey<String>('community_search_ball')));
    await tester.pumpAndSettle();
    expect(taps(), 1);
  });

  testWidgets('拖动后位置比例落盘，拖动不算点击', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final int Function() taps = await pumpBall(tester, bounds: const Size(width, height));

    await tester.drag(
      find.byKey(const ValueKey<String>('community_search_ball')),
      const Offset(-120, -200),
    );
    await tester.pumpAndSettle();

    expect(taps(), 0);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('community.ball.dx'), isNotNull);
    expect(prefs.getDouble('community.ball.dy'), isNotNull);
    expect(prefs.getDouble('community.ball.dx')!, lessThan(0.9));
    expect(prefs.getDouble('community.ball.dy')!, lessThan(0.85));
  });

  testWidgets('再次挂载时从落盘的比例恢复位置', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'community.ball.dx': 0.5,
      'community.ball.dy': 0.25,
    });
    await pumpBall(tester, bounds: const Size(width, height));

    final Offset position = tester.getTopLeft(
      find.byKey(const ValueKey<String>('community_search_ball')),
    );
    expect(position.dx, closeTo((width - 56) * 0.5, 0.5));
    expect(position.dy, closeTo((height - 56) * 0.25, 0.5));
  });
}
