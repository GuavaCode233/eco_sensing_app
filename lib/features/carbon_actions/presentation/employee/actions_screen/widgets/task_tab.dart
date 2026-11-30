import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../../../../models/action_task.dart';
import '../../../../providers/action_tasks_provider.dart';
import '../../paper_upload/paper_upload_page.dart';
import 'action_category_selector.dart';
import 'action_task_card.dart';
import 'action_task_stats_card.dart';

/// i減碳「任務」分頁：統計卡、類別選擇器與參與任務列表
class TaskTab extends ConsumerWidget {
  const TaskTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(filteredActionTasksProvider);

    return CustomScrollView(
      key: const PageStorageKey('i-reduce-task-tab'),
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: ActionTaskStatsCard(),
          ),
        ),
        const SliverToBoxAdapter(child: ActionCategorySelector()),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (tasks.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyCategoryHint(),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ActionTaskCard(
                    task: task,
                    onInfoPressed: () => _showTaskExplanation(context, task),
                    onTaskPressed: () => _handleTaskAction(context, task),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _showTaskExplanation(BuildContext context, ActionTask task) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(
                    AppDecorations.cardRadius,
                  ),
                ),
                child: Icon(
                  actionTaskIcon(task.icon),
                  color: AppColors.greenAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  task.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.explanation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(
                    AppDecorations.cardRadius,
                  ),
                  border: Border.all(
                    color: AppColors.greenAccent.withValues(alpha: 0.2),
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _RewardColumn(
                      icon: Icons.local_fire_department,
                      label: '經驗值',
                      value: '+${task.exp}',
                      color: AppColors.gold,
                    ),
                    _RewardColumn(
                      icon: Icons.stars_rounded,
                      label: '點數',
                      value: '+${task.points}',
                      color: AppColors.greenAccent,
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('關閉'),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
          ),
        );
      },
    );
  }

  void _handleTaskAction(BuildContext context, ActionTask task) {
    switch (task.interaction) {
      case TaskInteraction.scan:
        Navigator.pushNamed(
          context,
          '/scan',
          arguments: {'taskTitle': task.title, 'taskId': task.id},
        );
      case TaskInteraction.manualUpload:
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => PaperUploadPage(task: task)));
      case TaskInteraction.uptimeProgress:
      case TaskInteraction.cloudTrash:
        break; // 由 Eco-Agent 上傳自動完成，無按鈕
    }
  }
}

class _RewardColumn extends StatelessWidget {
  const _RewardColumn({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _EmptyCategoryHint extends ConsumerWidget {
  const _EmptyCategoryHint();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(selectedActionTaskCategoryProvider);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text('此類別暫無任務', style: Theme.of(context).textTheme.titleMedium),
            if (category != null) ...[
              const SizedBox(height: 4),
              Text(
                '「$category」相關任務即將推出',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
