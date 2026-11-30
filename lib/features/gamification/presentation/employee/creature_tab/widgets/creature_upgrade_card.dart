import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import '../../../../models/creature.dart';
import '../../../../providers/creature_provider.dart';
import '../../../../providers/wallet_provider.dart';

/// 花點數升級，提高產出率
class CreatureUpgradeCard extends ConsumerWidget {
  const CreatureUpgradeCard({
    super.key,
    required this.creature,
    required this.onUpgrade,
  });

  final Creature creature;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(creatureProvider.notifier);
    final points = ref.watch(walletProvider.select((w) => w.points));
    final cost = notifier.upgradeCostOf(creature);
    final rate = notifier.pointsPerHourOf(creature);
    final nextRate = notifier.pointsPerHourOf(
      creature.copyWith(level: creature.level + 1),
    );
    final affordable = points >= cost;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.greenLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: AppColors.greenAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '升級到 Lv.${creature.level + 1}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '產出 $rate → '),
                      TextSpan(
                        text: '$nextRate',
                        style: const TextStyle(
                          color: AppColors.greenAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(text: ' 點／小時'),
                    ],
                  ),
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (!affordable)
                  Text(
                    '還差 ${cost - points} 點',
                    style: textTheme.labelSmall?.copyWith(color: AppColors.red),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: affordable ? onUpgrade : null,
            icon: const Icon(
              Icons.stars_rounded,
              size: 18,
              color: AppColors.gold,
            ),
            label: Text('$cost'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.starbucksGreen,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}
