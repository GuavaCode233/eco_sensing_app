import 'package:eco_sensing_app/features/gamification/presentation/employee/creature_tab/creature_tab.dart';
import 'package:eco_sensing_app/features/gamification/providers/creature_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 分頁有無限循環動畫與每秒計時器，無法用 pumpAndSettle；改為逐格推進
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('creature tab: collect, upgrade, switch active', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: CreatureTab())),
      ),
    );
    await settle(tester);

    // 展示中：小芽 Lv.4 普通，產出 (5+3)*1 = 8 點／小時，已累積 3 小時 = 24 點
    expect(find.text('小芽'), findsWidgets);
    expect(find.textContaining('產出 8 點／小時'), findsOneWidget);
    expect(find.text('收取 +24'), findsOneWidget);

    await tester.tap(find.text('收取 +24'));
    await settle(tester);
    expect(container.read(walletProvider).points, 860 + 24);
    expect(find.text('收取'), findsOneWidget); // 已清空，按鈕停用

    // 升級：花 4 × 200 = 800 點，產出 8 → 9
    await tester.tap(find.text('800'));
    await settle(tester);
    expect(container.read(walletProvider).points, 884 - 800);
    expect(container.read(creatureProvider).active.level, 5);
    expect(find.textContaining('產出 9 點／小時'), findsOneWidget);

    // 切換到刺刺（9 小時，超過 8 小時上限）
    await tester.tap(find.text('刺刺'));
    await settle(tester);
    expect(container.read(creatureProvider).activeId, 'hedgehog');
    expect(find.textContaining('已停止累積'), findsOneWidget);
    expect(find.text('收取 +72'), findsOneWidget);
  });
}
