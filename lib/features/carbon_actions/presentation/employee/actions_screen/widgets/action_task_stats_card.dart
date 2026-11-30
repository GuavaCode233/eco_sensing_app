import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import 'package:eco_sensing_app/features/carbon_actions/providers/action_tasks_provider.dart';

/// 任務分頁統計：回饋綁參與（2.1 [D2]），不顯示減碳量
class ActionTaskStatsCard extends ConsumerWidget {
  const ActionTaskStatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(actionTaskStatsProvider);

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: '本月參與次數',
                  value: '${stats.monthlyParticipations}',
                  icon: Icons.how_to_reg_outlined,
                  color: AppColors.greenAccent,
                ),
              ),
              Container(width: 1, height: 44, color: AppColors.ceramic),
              Expanded(
                child: _StatItem(
                  label: '本月獲得點數',
                  value: '${stats.monthlyPointsEarned}',
                  icon: Icons.stars_rounded,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.ceramic),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '今日任務',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '${stats.completedToday} / ${stats.totalTasks}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.starbucksGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDecorations.pillRadius),
            child: LinearProgressIndicator(
              value: stats.todayProgress,
              minHeight: 8,
              backgroundColor: AppColors.ceramic,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.greenAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
