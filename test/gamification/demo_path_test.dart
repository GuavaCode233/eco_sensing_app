import 'package:eco_sensing_app/features/carbon_actions/presentation/employee/actions_screen/actions_screen.dart';
import 'package:eco_sensing_app/features/gamification/presentation/employee/shared/widgets/demo_data_badge.dart';
import 'package:eco_sensing_app/features/gamification/providers/creature_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/monthly_participation_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 頁面有無限循環動畫與每秒計時器，無法用 pumpAndSettle；改為逐格推進
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

/// P6 展示路徑：完成任務 → 小生物收取 → 購買道具 → 點數換碳幣 → 查看本月結算
void main() {
  testWidgets('report demo path stays consistent end to end', (tester) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Eco-Agent 在線計時器掛在 provider 上，測試結束前須先釋放 container
    final c = ProviderContainer();
    int points() => c.read(walletProvider).points;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: IReduceCarbonPage()),
      ),
    );
    await settle(tester);
    expect(find.byType(DemoDataBadge), findsOneWidget);
    expect(find.text('示意資料・機制未實測'), findsOneWidget);
    expect(points(), 860);

    // 1. 完成任務：手動上傳用紙量 +15 點、手動上傳 +1
    await tapVisible(tester, find.text('前往上傳'));
    await tester.tap(find.textContaining('送出'));
    await settle(tester);
    expect(points(), 875);
    expect(c.read(monthlyParticipationProvider).manualUploads, 4);

    // 2. 小生物收取：小芽 3 小時 × 8 點 = 24 點
    await tester.tap(find.text('小生物'));
    await settle(tester);
    await tapVisible(tester, find.text('收取 +24'));
    expect(points(), 899);

    // 3. 購買道具：圍巾 200 點，自動穿在小芽身上
    await tester.tap(find.text('商店'));
    await settle(tester);
    await tapVisible(tester, find.text('200'));
    await tester.tap(find.widgetWithText(FilledButton, '購買'));
    await settle(tester);
    expect(points(), 699);
    expect(c.read(creatureProvider).active.outfitItemId, 'outfit_scarf');

    // 4. 點數換碳幣：1 碳幣 = 100 點
    final coinsBefore = c.read(walletProvider).carbonCoins;
    await tapVisible(tester, find.text('兌換（−100 點）'));
    expect(points(), 599);
    expect(c.read(walletProvider).carbonCoins, coinsBefore + 1);

    // 5. 本月結算：參與分 18×1 + 12×2 + 4×1 = 46，預計碳幣 23
    await tester.fling(
      find.byType(NestedScrollView),
      const Offset(0, 3000),
      3000,
    );
    await settle(tester);
    await tapVisible(tester, find.text('本月結算'));
    expect(find.text('各模組參與明細'), findsOneWidget);
    expect(find.text('46'), findsOneWidget);
    expect(find.text('+23'), findsNWidgets(2)); // 頁首預計碳幣與彈窗一致
    expect(find.text('4 次'), findsOneWidget);
    final earned = c.read(walletProvider).pointsEarnedInMonth(DateTime.now());
    expect(find.text('+$earned'), findsOneWidget);
    expect(find.text('示意資料・機制未實測'), findsNWidgets(2)); // 頁首 + 彈窗

    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
