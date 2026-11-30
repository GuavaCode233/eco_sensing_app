import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../../../../models/ranking_entry.dart';
import '../../../../providers/gamification_config_provider.dart';

/// 綜合參與分的組成：各項數量 × 權重 = 分數
class ScoreBreakdown extends ConsumerWidget {
  const ScoreBreakdown({super.key, required this.entry});

  final RankingEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(gamificationConfigProvider);
    final parts = [
      (
        Icons.how_to_reg_outlined,
        '歸戶',
        entry.attributions,
        '筆',
        config.weightAttribution,
      ),
      (
        Icons.computer_outlined,
        '在線',
        entry.ecoAgentOnlineDays,
        '天',
        config.weightEcoAgentOnlineDay,
      ),
      (
        Icons.upload_file_outlined,
        '上傳',
        entry.manualUploads,
        '次',
        config.weightManualUpload,
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: AppDecorations.tintedSurface(AppColors.greenAccent),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(parts[i].$1, size: 14, color: AppColors.greenAccent),
                      const SizedBox(width: 2),
                      Text(
                        parts[i].$2,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${parts[i].$3}${parts[i].$4} ×${parts[i].$5}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.starbucksGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '= ${parts[i].$3 * parts[i].$5} 分',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
