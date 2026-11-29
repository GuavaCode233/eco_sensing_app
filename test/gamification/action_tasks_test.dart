import 'package:eco_sensing_app/features/carbon_actions/models/action_task.dart';
import 'package:eco_sensing_app/features/carbon_actions/presentation/employee/actions_screen/actions_screen.dart';
import 'package:eco_sensing_app/features/carbon_actions/presentation/employee/paper_upload/paper_upload_page.dart';
import 'package:eco_sensing_app/features/carbon_actions/providers/action_tasks_provider.dart';
import 'package:eco_sensing_app/features/carbon_actions/providers/task_progress_provider.dart';
import 'package:eco_sensing_app/features/gamification/models/points_transaction.dart';
import 'package:eco_sensing_app/features/gamification/providers/monthly_participation_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:eco_sensing_app/features/user/providers/current_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('task list matches 1.7 participation tasks', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final titles = c.read(availableActionTasksProvider).map((t) => t.title);
    expect(titles, [
      '歸戶投入垃圾',
      '掃描登錄出差',
      'Eco-Agent 維持上傳',
      '手動上傳用紙量',
      '清空雲端垃圾桶',
    ]);
  });

  test('completeTask grants EXP + points, logs, and counts participation', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final tasks = c.read(availableActionTasksProvider);
    ActionTask byKind(ParticipationKind k) =>
        tasks.firstWhere((t) => t.participation == k);
    final notifier = c.read(completedActionTasksProvider.notifier);

    final trash = tasks.first;
    final expBefore = c.read(currentUserProvider).totalExp;
    final pointsBefore = c.read(walletProvider).points;
    notifier.completeTask(trash);

    expect(c.read(currentUserProvider).totalExp, expBefore + trash.exp);
    expect(c.read(walletProvider).points, pointsBefore + trash.points);
    final tx = c.read(walletProvider).transactions.first;
    expect(tx.source, PointsSource.task);
    expect(tx.description, trash.title);
    expect(c.read(monthlyParticipationProvider).attributions, 19);
    expect(c.read(completedActionTasksProvider), contains(trash.id));

    notifier.completeTask(byKind(ParticipationKind.ecoAgentOnline));
    notifier.completeTask(byKind(ParticipationKind.manualUpload));
    notifier.completeTask(byKind(ParticipationKind.none));
    final p = c.read(monthlyParticipationProvider);
    expect(p.ecoAgentOnlineDays, 13);
    expect(p.manualUploads, 4);
    expect(p.attributions, 19); // 清空雲端垃圾桶不計參與
    expect(c.read(actionTaskStatsProvider).completedToday, 4);
  });

  test('Eco-Agent uptime auto-completes the task once at the target', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final uptime = c.read(ecoAgentUptimeProvider.notifier);
    final pointsBefore = c.read(walletProvider).points;

    uptime.addOnlineTime(const Duration(hours: 1)); // 7h30m，未達標
    expect(
      c.read(completedActionTasksProvider),
      isNot(contains(ecoAgentTaskId)),
    );

    uptime.addOnlineTime(const Duration(minutes: 30)); // 8h，達標
    expect(c.read(completedActionTasksProvider), contains(ecoAgentTaskId));
    expect(c.read(monthlyParticipationProvider).ecoAgentOnlineDays, 13);

    uptime.addOnlineTime(const Duration(minutes: 30)); // 不重複發獎
    expect(c.read(walletProvider).points, pointsBefore + 10);
  });

  testWidgets('task cards: no simulate button; progress, amount, upload page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: IReduceCarbonPage())),
    );
    await settle(tester);
    expect(find.text('模擬完成'), findsNothing);
    expect(find.text('0 / 5'), findsOneWidget);

    await tester.drag(find.byType(NestedScrollView), const Offset(0, -2000));
    await settle(tester);
    expect(find.text('6 小時 30 分 / 8 小時'), findsOneWidget);
    expect(find.text('1.24 GB'), findsOneWidget);

    await tester.tap(find.text('前往上傳'));
    await settle(tester);
    expect(find.byType(PaperUploadPage), findsOneWidget);

    await tester.tap(find.textContaining('送出'));
    await settle(tester);
    expect(find.byType(PaperUploadPage), findsNothing);
    expect(find.text('已上傳 120 張用紙量：+15 EXP、+15 點'), findsOneWidget);

    await tester.drag(find.byType(NestedScrollView), const Offset(0, 2000));
    await settle(tester);
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('22 次'), findsOneWidget); // 本月參與 21 → 22
  });
}
