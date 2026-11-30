import 'package:flutter/material.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';

/// 報告展示用標示的統一開關：正式資料上線或不需標示時改為 false。
///
/// 依 1.7 狀態聲明，遊戲化雛形使用前端模擬資料、數值皆為示意、機制未經實測。
const kShowGamificationDemoBadge = true;

/// 「示意資料・機制未實測」小標
class DemoDataBadge extends StatelessWidget {
  const DemoDataBadge({super.key, this.onDark = false});

  /// 放在深色底（綠色標題帶）上時使用白字
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (!kShowGamificationDemoBadge) return const SizedBox.shrink();
    final color = onDark ? AppColors.white : AppColors.gold;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: onDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(AppDecorations.pillRadius),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.science_outlined, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            '示意資料・機制未實測',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: onDark ? AppColors.white : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
