import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/features/gamification/providers/monthly_participation_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:eco_sensing_app/features/user/providers/current_user_provider.dart';
import '../models/action_task.dart';

/// i減碳頁面可選類別（「全部」為 null），依感測模組分類
const actionTaskCategories = ['差旅', '廢棄物', '數位', '辦公'];

/// 參與任務列表（1.7「完成碳盤查任務」）。
/// 電梯（v31 停用）、餐飲、大眾運輸、腳踏車、共乘等範疇外任務已移除。
final availableActionTasksProvider = Provider<List<ActionTask>>((ref) {
  return const [
    ActionTask(
      id: 1,
      icon: 'delete_outline',
      title: '歸戶投入垃圾',
      description: '投入前感應智慧垃圾桶，把這次投入歸戶到你名下',
      explanation:
          '投入垃圾前以手機感應垃圾桶，這次投入就會歸戶到你名下並獲得回饋。不感應也可以直接投入，只是不會計入你的參與。回饋只看有沒有參與，不看垃圾量多寡。',
      category: '廢棄物',
      exp: 20,
      points: 20,
      participation: ParticipationKind.attribution,
      interaction: TaskInteraction.scan,
    ),
    ActionTask(
      id: 2,
      icon: 'flight_takeoff',
      title: '掃描登錄出差',
      description: '拍攝或上傳差旅單據，登錄這趟出差',
      explanation:
          '拍攝或上傳機票、計程車發票、住宿單據等差旅單據，系統辨識後登錄差旅紀錄。每登錄一筆即獲得回饋，回饋與該趟碳排高低無關。',
      category: '差旅',
      exp: 30,
      points: 30,
      participation: ParticipationKind.attribution,
      interaction: TaskInteraction.scan,
    ),
    ActionTask(
      id: 3,
      icon: 'computer',
      title: 'Eco-Agent 維持上傳',
      description: '保持電腦上的 Eco-Agent 綁定並持續上傳',
      explanation:
          '電腦上的 Eco-Agent 保持綁定並持續上傳用電與雲端使用資料，當天在線時間達標即自動完成。在線天數會計入本月參與，影響月結算的碳幣。',
      category: '數位',
      exp: 10,
      points: 10,
      participation: ParticipationKind.ecoAgentOnline,
      interaction: TaskInteraction.uptimeProgress,
    ),
    ActionTask(
      id: 4,
      icon: 'description',
      title: '手動上傳用紙量',
      description: '回報本期列印用紙張數',
      explanation: '回報本期的列印用紙張數，補足印表機無法自動感測的部分。每次上傳計入本月參與。',
      category: '辦公',
      exp: 15,
      points: 15,
      participation: ParticipationKind.manualUpload,
      interaction: TaskInteraction.manualUpload,
    ),
    ActionTask(
      id: 5,
      icon: 'delete_sweep',
      title: '清空雲端垃圾桶',
      description: '清空雲端硬碟垃圾桶，釋放仍在耗能的儲存空間',
      explanation: '雲端硬碟垃圾桶裡的檔案仍佔用儲存空間、仍在耗能。清空後，Eco-Agent 下次上傳即可確認完成。',
      category: '數位',
      exp: 15,
      points: 15,
      participation: ParticipationKind.none,
      interaction: TaskInteraction.cloudTrash,
    ),
  ];
});

/// 今日已完成的任務 ID（模擬資料，存在記憶體）
final completedActionTasksProvider =
    NotifierProvider<CompletedActionTasksNotifier, Set<int>>(
      CompletedActionTasksNotifier.new,
    );

class CompletedActionTasksNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  /// 記錄一次任務事件：發放 EXP 與點數、寫入流水、計入本月參與，並標示今日完成。
  /// 每筆事件各自發獎（對應 REWARD_TRANSACTION 一事件一列），
  /// 所以同一任務今天做第二次仍會發獎。
  void completeTask(ActionTask task) {
    ref
        .read(currentUserProvider.notifier)
        .addRewards(
          exp: task.exp,
          points: task.points,
          description: task.title,
        );

    final participation = ref.read(monthlyParticipationProvider.notifier);
    switch (task.participation) {
      case ParticipationKind.attribution:
        participation.recordAttribution(task.category);
      case ParticipationKind.ecoAgentOnline:
        participation.recordEcoAgentOnlineDay();
      case ParticipationKind.manualUpload:
        participation.recordManualUpload();
      case ParticipationKind.none:
        break;
    }

    state = {...state, task.id};
  }
}

/// 目前選中的任務類別（null = 全部）
final selectedActionTaskCategoryProvider =
    NotifierProvider<SelectedActionTaskCategoryNotifier, String?>(
      SelectedActionTaskCategoryNotifier.new,
    );

class SelectedActionTaskCategoryNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void selectCategory(String? category) {
    state = category;
  }
}

/// 依類別篩選後的任務列表（未完成優先）
final filteredActionTasksProvider = Provider<List<ActionTask>>((ref) {
  final tasks = ref.watch(availableActionTasksProvider);
  final category = ref.watch(selectedActionTaskCategoryProvider);
  final completed = ref.watch(completedActionTasksProvider);

  final filtered = category == null
      ? tasks
      : tasks.where((task) => task.category == category).toList();

  final sorted = [...filtered]
    ..sort((a, b) {
      final aDone = completed.contains(a.id);
      final bDone = completed.contains(b.id);
      if (aDone == bDone) return a.id.compareTo(b.id);
      return aDone ? 1 : -1;
    });

  return sorted;
});

/// 各類別未完成任務數（null key = 全部）
final pendingTaskCountProvider = Provider<Map<String?, int>>((ref) {
  final tasks = ref.watch(availableActionTasksProvider);
  final completed = ref.watch(completedActionTasksProvider);

  int pendingFor(String? category) {
    return tasks
        .where(
          (t) =>
              (category == null || t.category == category) &&
              !completed.contains(t.id),
        )
        .length;
  }

  return {
    null: pendingFor(null),
    for (final category in actionTaskCategories) category: pendingFor(category),
  };
});

/// 任務分頁統計：今日完成數、本月參與次數、本月獲得點數
class ActionTaskStats {
  const ActionTaskStats({
    required this.completedToday,
    required this.totalTasks,
    required this.monthlyParticipations,
    required this.monthlyPointsEarned,
  });

  final int completedToday;
  final int totalTasks;
  final int monthlyParticipations;
  final int monthlyPointsEarned;

  double get todayProgress =>
      totalTasks == 0 ? 0 : (completedToday / totalTasks).clamp(0.0, 1.0);
}

final actionTaskStatsProvider = Provider<ActionTaskStats>((ref) {
  final tasks = ref.watch(availableActionTasksProvider);
  final completedIds = ref.watch(completedActionTasksProvider);
  final participation = ref.watch(monthlyParticipationProvider);
  final wallet = ref.watch(walletProvider);

  return ActionTaskStats(
    completedToday: tasks.where((t) => completedIds.contains(t.id)).length,
    totalTasks: tasks.length,
    monthlyParticipations: participation.actionCount,
    monthlyPointsEarned: wallet.pointsEarnedInMonth(DateTime.now()),
  );
});
