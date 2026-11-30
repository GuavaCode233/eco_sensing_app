import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../../../../providers/gamification_config_provider.dart';

/// 排行指標（所有部門同一個綜合參與分）+ 前三名點數獎勵
class MetricsInfoCard extends ConsumerWidget {
  const MetricsInfoCard({super.key});

  static const _medalColors = [
    AppColors.gold,
    AppColors.silver,
    AppColors.bronze,
  ];
  static const _rankLabels = ['1st', '2nd', '3rd'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(gamificationConfigProvider);
    final rewards = config.leaderboardRewardPoints;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
          border: Border.all(color: AppColors.ceramic),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '綜合參與分 = 歸戶筆數 ×${config.weightAttribution}'
              '＋Eco-Agent 在線天數 ×${config.weightEcoAgentOnlineDay}'
              '＋手動上傳 ×${config.weightManualUpload}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '所有部門使用同一指標，依參與排名，不比較碳排量',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Text(
                    '獎勵：',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  for (var i = 0; i < rewards.length && i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _RewardBadge(
                        rank: _rankLabels[i],
                        reward: '${rewards[i]} 點',
                        color: _medalColors[i],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardBadge extends StatelessWidget {
  const _RewardBadge({
    required this.rank,
    required this.reward,
    required this.color,
  });

  final String rank;
  final String reward;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDecorations.pillRadius),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.stars_rounded, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            '$rank · $reward',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
