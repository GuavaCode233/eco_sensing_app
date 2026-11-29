import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import 'package:eco_sensing_app/features/carbon_actions/models/action_task.dart';
import 'package:eco_sensing_app/features/carbon_actions/providers/action_tasks_provider.dart';
import 'package:eco_sensing_app/features/carbon_actions/providers/task_progress_provider.dart';

/// 任務圖示名稱 → Material Icon
IconData actionTaskIcon(String iconName) {
  const iconMap = {
    'flight_takeoff': Icons.flight_takeoff,
    'delete_outline': Icons.delete_outline,
    'computer': Icons.computer,
    'description': Icons.description_outlined,
    'delete_sweep': Icons.delete_sweep_outlined,
  };
  return iconMap[iconName] ?? Icons.task_alt;
}

class ActionTaskCard extends ConsumerWidget {
  const ActionTaskCard({
    super.key,
    required this.task,
    this.onInfoPressed,
    this.onTaskPressed,
  });

  final ActionTask task;
  final VoidCallback? onInfoPressed;

  /// 跳轉型任務（掃描、手動上傳）的按鈕動作
  final VoidCallback? onTaskPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = ref.watch(
      completedActionTasksProvider.select((ids) => ids.contains(task.id)),
    );
    final textTheme = Theme.of(context).textTheme;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: isCompleted ? 0.72 : 1,
      child: Container(
        decoration: AppDecorations.card().copyWith(
          color: isCompleted ? AppColors.neutralCool : AppColors.white,
          border: Border.all(
            color: AppColors.greenAccent.withValues(
              alpha: isCompleted ? 0.35 : 0.25,
            ),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.greenLight,
                    borderRadius: BorderRadius.circular(
                      AppDecorations.cardRadius,
                    ),
                  ),
                  child: Icon(
                    actionTaskIcon(task.icon),
                    size: 28,
                    color: isCompleted
                        ? AppColors.starbucksGreen
                        : AppColors.greenAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (isCompleted)
                            const _CompletionBadge(label: '今日已完成'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onInfoPressed,
                  icon: const Icon(Icons.info_outline),
                  iconSize: 20,
                  color: AppColors.textSecondary,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _RewardChip(
                    icon: Icons.local_fire_department,
                    label: 'EXP',
                    value: task.exp,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RewardChip(
                    icon: Icons.stars_rounded,
                    label: '點數',
                    value: task.points,
                    color: AppColors.greenAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isCompleted)
              Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 16,
                    color: AppColors.greenAccent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '回饋已入帳，已計入本月參與',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.greenAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            else
              _TaskAction(task: task, onPressed: onTaskPressed),
          ],
        ),
      ),
    );
  }
}

/// 未完成任務的卡片底部：依互動方式顯示按鈕、進度條或可清除量
class _TaskAction extends StatelessWidget {
  const _TaskAction({required this.task, this.onPressed});

  final ActionTask task;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return switch (task.interaction) {
      TaskInteraction.scan => _ActionButton(
        icon: Icons.arrow_forward,
        label: '進行任務',
        onPressed: onPressed,
      ),
      TaskInteraction.manualUpload => _ActionButton(
        icon: Icons.upload_outlined,
        label: '前往上傳',
        onPressed: onPressed,
      ),
      TaskInteraction.uptimeProgress => const _UptimeProgress(),
      TaskInteraction.cloudTrash => const _CloudTrashAmount(),
    };
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

/// Eco-Agent 今日在線時間進度條
class _UptimeProgress extends ConsumerWidget {
  const _UptimeProgress();

  static String _format(Duration d) {
    final minutes = d.inMinutes.remainder(60);
    return minutes == 0 ? '${d.inHours} 小時' : '${d.inHours} 小時 $minutes 分';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(ecoAgentUptimeProvider);
    final progress = (online.inSeconds / ecoAgentDailyTarget.inSeconds).clamp(
      0.0,
      1.0,
    );
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '今日在線',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '${_format(online)} / ${_format(ecoAgentDailyTarget)}',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.starbucksGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDecorations.pillRadius),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.ceramic,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.greenAccent,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '保持 Eco-Agent 在線，達標後自動完成',
          style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// 雲端硬碟垃圾桶可清除量
class _CloudTrashAmount extends ConsumerWidget {
  const _CloudTrashAmount();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gb = ref.watch(driveTrashGbProvider);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: AppDecorations.tintedSurface(AppColors.greenAccent),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_outlined,
            size: 20,
            color: AppColors.greenAccent,
          ),
          const SizedBox(width: 8),
          Text('可清除', style: textTheme.labelSmall),
          const SizedBox(width: 6),
          Text(
            '${gb.toStringAsFixed(2)} GB',
            style: textTheme.titleSmall?.copyWith(
              color: AppColors.starbucksGreen,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '清空後由 Eco-Agent 上傳確認',
              textAlign: TextAlign.end,
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardChip extends StatelessWidget {
  const _RewardChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold);
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text('$label +$value', style: style),
        ],
      ),
    );
  }
}

class _CompletionBadge extends StatelessWidget {
  const _CompletionBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.greenAccent,
        borderRadius: BorderRadius.circular(AppDecorations.pillRadius),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
