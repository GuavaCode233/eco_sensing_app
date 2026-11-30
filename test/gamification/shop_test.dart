import 'package:eco_sensing_app/features/gamification/presentation/employee/shop_tab/shop_tab.dart';
import 'package:eco_sensing_app/features/gamification/models/points_transaction.dart';
import 'package:eco_sensing_app/features/gamification/providers/creature_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/shop_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:eco_sensing_app/features/dashboard/presentation/employee/widgets/dashboard_header.dart';
import 'package:eco_sensing_app/features/user/presentation/employee/profile_screen/widgets/profile_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('buy spends points and auto-equips; one frame equipped at a time', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final shop = c.read(shopProvider.notifier);

    expect(shop.buy('outfit_top_hat'), PurchaseResult.alreadyOwned);
    expect(shop.buy('frame_leaf'), PurchaseResult.success); // 250
    expect(c.read(walletProvider).points, 610);
    expect(c.read(equippedAvatarFrameProvider)?.id, 'frame_leaf');

    expect(shop.buy('frame_ocean'), PurchaseResult.success); // 350
    expect(c.read(walletProvider).points, 260);
    expect(c.read(equippedAvatarFrameProvider)?.id, 'frame_ocean');

    shop.equip('frame_leaf');
    expect(c.read(equippedAvatarFrameProvider)?.id, 'frame_leaf');
    shop.unequip('frame_leaf');
    expect(c.read(equippedAvatarFrameProvider), isNull);

    expect(shop.buy('frame_gold'), PurchaseResult.insufficientPoints);
    expect(c.read(walletProvider).points, 260);
  });

  test('outfits equip onto the active creature', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final shop = c.read(shopProvider.notifier);

    expect(shop.buy('outfit_scarf'), PurchaseResult.success);
    expect(c.read(creatureProvider).active.outfitItemId, 'outfit_scarf');
    shop.unequip('outfit_scarf');
    expect(c.read(creatureProvider).active.outfitItemId, isNull);

    c.read(creatureProvider.notifier).setActive('turtle');
    shop.equip('outfit_top_hat');
    expect(c.read(creatureProvider).active.outfitItemId, 'outfit_top_hat');
  });

  testWidgets('shop tab: buy flow, exchange and disabled vouchers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: Scaffold(body: ShopTab())),
      ),
    );
    await settle(tester);

    // 服裝：紳士帽已持有且裝在小芽身上
    expect(find.text('已裝備'), findsOneWidget);

    // 購買圍巾：確認後花 200 點並裝備
    await tester.tap(find.text('200'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, '購買'));
    await settle(tester);
    expect(c.read(walletProvider).points, 660);
    expect(c.read(creatureProvider).active.outfitItemId, 'outfit_scarf');

    // 切到頭像框分類
    await tester.tap(find.text('頭像框'));
    await settle(tester);
    expect(find.text('葉片框'), findsOneWidget);

    // 點數換碳幣：預設 1 枚，按 + 到 2 枚，兌換花 200 點
    await tester.tap(find.byIcon(Icons.add));
    await settle(tester);
    await tester.tap(find.text('兌換（−200 點）'));
    await settle(tester);
    expect(c.read(walletProvider).points, 460);
    expect(c.read(walletProvider).carbonCoins, 1252);

    // 禮券按鈕停用
    final voucher = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, '示意，尚未開放').first,
    );
    expect(voucher.onPressed, isNull);
  });

  testWidgets('exchange disabled with explanation when monthly cap reached', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final c = ProviderContainer();
    addTearDown(c.dispose);
    final wallet = c.read(walletProvider.notifier);
    wallet.earn(points: 5000, source: PointsSource.task, description: 't');
    wallet.exchangeToCarbonCoins(wallet.remainingMonthlyExchange());
    expect(wallet.remainingMonthlyExchange(), 0);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: Scaffold(body: ShopTab())),
      ),
    );
    await settle(tester);
    expect(find.textContaining('本月兌換額度已用完'), findsOneWidget);
    expect(find.textContaining('兌換（'), findsNothing);

    await tester.tap(find.text('為何設上限'));
    await settle(tester);
    expect(find.textContaining('1.7 [D2]'), findsOneWidget);
  });

  testWidgets('equipped avatar frame shows on home and profile headers', (
    tester,
  ) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          home: Scaffold(
            body: Column(children: [DashboardHeader(), ProfileHeader()]),
          ),
        ),
      ),
    );
    expect(find.text('🌿'), findsNothing);

    c.read(shopProvider.notifier).buy('frame_leaf');
    await tester.pump();
    expect(find.text('🌿'), findsNWidgets(2));
  });
}
