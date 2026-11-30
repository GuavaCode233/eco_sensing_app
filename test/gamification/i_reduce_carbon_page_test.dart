import 'package:eco_sensing_app/features/carbon_actions/presentation/employee/actions_screen/actions_screen.dart';
import 'package:eco_sensing_app/features/gamification/presentation/employee/shared/widgets/reward_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 頁面有無限循環的小生物動畫，無法用 pumpAndSettle；改為逐格推進
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('i減碳 shows summary + tabs without auto popup or overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: IReduceCarbonPage())),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Lv.7'), findsOneWidget);
    expect(find.text('430 / 500 EXP'), findsOneWidget);
    expect(find.text('本月參與'), findsOneWidget);
    expect(find.byType(RewardCard), findsNothing); // 不再自動彈出

    await tester.tap(find.text('商店'));
    await settle(tester);
    expect(find.text('外觀道具'), findsOneWidget);

    await tester.tap(find.text('小生物'));
    await settle(tester);
    expect(find.text('累積產出'), findsOneWidget);

    // 回任務分頁並往下捲，TabBar 應保持釘選
    await tester.tap(find.text('任務'));
    await settle(tester);
    await tester.drag(find.byType(NestedScrollView), const Offset(0, -600));
    await settle(tester);
    expect(find.text('任務'), findsOneWidget);
  });

  testWidgets('本月結算 button opens the participation settlement dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: IReduceCarbonPage())),
    );
    await settle(tester);
    expect(find.byType(RewardCard), findsNothing);

    await tester.tap(find.text('本月結算'));
    await settle(tester);
    expect(find.byType(RewardCard), findsOneWidget);
    expect(find.text('各模組參與明細'), findsOneWidget);
    expect(find.textContaining('kg CO₂e'), findsNothing);
    expect(find.textContaining('12.5%'), findsNothing);
  });
}
