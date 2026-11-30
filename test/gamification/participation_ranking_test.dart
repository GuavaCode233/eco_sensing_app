import 'package:eco_sensing_app/features/carbon_actions/providers/action_tasks_provider.dart';
import 'package:eco_sensing_app/features/dashboard/presentation/employee/widgets/dashboard_header.dart';
import 'package:eco_sensing_app/features/gamification/presentation/employee/leaderboard_screen/emp_leaderboard_screen.dart';
import 'package:eco_sensing_app/features/gamification/presentation/employee/shared/widgets/reward_card.dart';
import 'package:eco_sensing_app/features/gamification/providers/monthly_participation_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/rankings_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rankings use the participation score; my row follows live data', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);

    // 我：歸戶 18 ×1 + 在線 12 ×2 + 上傳 3 ×1 = 45
    var rankings = c.read(departmentRankingsProvider('業務部'));
    var me = currentUserIn(rankings)!;
    expect(me.score, 45);
    expect(me.rank, 3);
    expect(rankings.map((e) => e.score), [56, 50, 45, 37, 29]);
    expect(rankings.take(3).map((e) => e.medal), [1, 2, 3]);

    // 參與量增加後排名上升：+6 筆歸戶 = 51 分，超過李美玲 50
    final p = c.read(monthlyParticipationProvider.notifier);
    for (var i = 0; i < 6; i++) {
      p.recordAttribution('廢棄物');
    }
    rankings = c.read(departmentRankingsProvider('業務部'));
    me = currentUserIn(rankings)!;
    expect(me.score, 51);
    expect(me.rank, 2);
  });

  test('travel task attribution counts toward the travel module', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final task = c
        .read(availableActionTasksProvider)
        .firstWhere((t) => t.title == '掃描登錄出差');
    c.read(completedActionTasksProvider.notifier).completeTask(task);
    final p = c.read(monthlyParticipationProvider);
    expect(p.travelAttributions, 7);
    expect(p.wasteAttributions, 12);
  });

  test('share rewards points up to the daily limit', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final w = c.read(walletProvider.notifier);
    expect(w.rewardShare(), 10);
    expect(w.rewardShare(), 10);
    expect(w.rewardShare(), 10);
    expect(w.rewardShare(), 0);
    expect(c.read(walletProvider).points, 890);
  });

  testWidgets('leaderboard shows score composition and point rewards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LeaderboardPage())),
    );
    await tester.pump();

    expect(find.text('與同事一起提升參與'), findsOneWidget);
    expect(find.text('45 分'), findsWidgets);
    expect(find.textContaining('綜合參與分 = 歸戶筆數'), findsOneWidget);
    expect(find.text('1st · 300 點'), findsOneWidget);
    expect(find.textContaining('kg'), findsNothing);
    expect(find.textContaining('碳幣'), findsNothing);
  });

  testWidgets('settlement dialog shows participation, not CO2', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: RewardCard())),
      ),
    );
    await tester.pump();

    expect(find.text('45'), findsOneWidget); // 綜合參與分
    expect(find.text('67%'), findsOneWidget); // 14 / 21
    expect(find.text('12 筆'), findsOneWidget);
    expect(find.text('+22'), findsOneWidget); // 45 ~/ 2
    expect(find.textContaining('電梯'), findsNothing);
  });

  testWidgets('home header shows points next to carbon coins', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: DashboardHeader())),
      ),
    );
    expect(find.text('點數'), findsOneWidget);
    expect(find.text('860'), findsOneWidget);
    expect(find.text('碳幣'), findsOneWidget);
  });
}
