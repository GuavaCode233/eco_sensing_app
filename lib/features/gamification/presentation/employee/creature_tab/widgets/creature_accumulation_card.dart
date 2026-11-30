import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import '../../../../models/creature.dart';
import '../../../../providers/creature_provider.dart';
import '../../../../providers/gamification_config_provider.dart';

/// 累積條：依時間累積點數，到離線上限即停止；按「收取」入帳
class CreatureAccumulationCard extends ConsumerWidget {
  const CreatureAccumulationCard({
    super.key,
    required this.creature,
    required this.now,
    required this.onCollect,
  });

  final Creature creature;
  final DateTime now;
  final VoidCallback onCollect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(creatureProvider.notifier);
    final capHours = ref.watch(
      gamificationConfigProvider.select((c) => c.creatureOfflineCapHours),
    );
    final rate = notifier.pointsPerHourOf(creature);
    final pending = notifier.pendingPointsOf(creature, now);
    final full = notifier.isFullOf(creature, now);
    final capPoints = rate * capHours;
    final elapsed = now.difference(creature.lastCollectedAt);
    final cap = Duration(hours: capHours);
    final progress = elapsed.isNegative
        ? 0.0
        : (elapsed.inSeconds / cap.inSeconds).clamp(0.0, 1.0);
    final textTheme = Theme.of(context).textTheme;
    final barColor = full ? AppColors.gold : AppColors.greenAccent;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.hourglass_bottom,
                size: 18,
                color: AppColors.gold,
              ),
              const SizedBox(width: 6),
              Text(
                '累積產出',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$pending / $capPoints 點',
                style: textTheme.titleSmall?.copyWith(
                  color: barColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDecorations.pillRadius),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.ceramic,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  full
                      ? '已達離線上限 $capHours 小時，已停止累積'
                      : '已累積 ${_formatElapsed(elapsed)}，'
                            '上限 $capHours 小時',
                  style: textTheme.bodySmall?.copyWith(
                    color: full ? AppColors.gold : AppColors.textSecondary,
                    fontWeight: full ? FontWeight.w600 : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: pending > 0 ? onCollect : null,
                icon: const Icon(Icons.download_rounded, size: 18),
                label: Text(pending > 0 ? '收取 +$pending' : '收取'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.greenAccent,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatElapsed(Duration d) {
    if (d.isNegative) return '0 分';
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return h > 0 ? '$h 小時 $m 分' : '$m 分';
  }
}
