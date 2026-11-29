import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'action_tasks_provider.dart';

/// Eco-Agent 每日在線目標（示意值）
const ecoAgentDailyTarget = Duration(hours: 8);

/// 「Eco-Agent 維持上傳」任務 ID
const ecoAgentTaskId = 3;

/// Eco-Agent 今日在線時間（假資料）。
/// App 開著時每分鐘累加一分鐘，達到 [ecoAgentDailyTarget] 即自動完成任務。
class EcoAgentUptimeNotifier extends Notifier<Duration> {
  @override
  Duration build() {
    final timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => addOnlineTime(const Duration(minutes: 1)),
    );
    ref.onDispose(timer.cancel);
    return const Duration(hours: 6, minutes: 30);
  }

  void addOnlineTime(Duration delta) {
    state += delta;
    if (state < ecoAgentDailyTarget) return;

    final completed = ref.read(completedActionTasksProvider);
    if (completed.contains(ecoAgentTaskId)) return;
    final task = ref
        .read(availableActionTasksProvider)
        .firstWhere((t) => t.id == ecoAgentTaskId);
    ref.read(completedActionTasksProvider.notifier).completeTask(task);
  }
}

final ecoAgentUptimeProvider =
    NotifierProvider<EcoAgentUptimeNotifier, Duration>(
      EcoAgentUptimeNotifier.new,
    );

/// 雲端硬碟垃圾桶可清除量（GB，假資料；對應 Eco-Agent 上傳的 usageInDriveTrash）
final driveTrashGbProvider = Provider<double>((ref) => 1.24);
