import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import 'package:eco_sensing_app/features/gamification/models/shop_item.dart';
import 'package:eco_sensing_app/features/gamification/presentation/employee/shared/widgets/creature_avatar.dart';
import 'package:eco_sensing_app/features/gamification/presentation/employee/shared/widgets/reward_card.dart';
import 'package:eco_sensing_app/features/gamification/providers/creature_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/monthly_participation_provider.dart';
import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import 'package:eco_sensing_app/features/user/providers/current_user_provider.dart';

/// i減碳頁上方的共同資訊：小生物、等級、點數、碳幣與本月彙整
class GamificationSummaryCard extends ConsumerWidget {
  const GamificationSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final creature = ref.watch(creatureProvider.select((s) => s.active));
    final level = ref.watch(userLevelProvider);
    final points = ref.watch(walletProvider.select((w) => w.points));
    final carbonCoins = ref.watch(walletProvider.select((w) => w.carbonCoins));
    final participation = ref.watch(monthlyParticipationProvider);
    final projectedCoins = ref.watch(projectedMonthlyCarbonCoinsProvider);
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              CreatureAvatar(
                emoji: creature.stageEmoji,
                accessoryEmoji: creatureOutfitEmoji(creature.outfitItemId),
                size: 44,
                backgroundColor: AppColors.greenLight,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Lv.${level.level}',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.starbucksGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${level.expIntoLevel} / ${level.expPerLevel} EXP',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppDecorations.pillRadius,
                      ),
                      child: LinearProgressIndicator(
                        value: level.progress,
                        minHeight: 8,
                        backgroundColor: AppColors.ceramic,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.greenAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _Balance(
                          icon: Icons.stars_rounded,
                          label: '點數',
                          value: points,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 16),
                        _Balance(
                          icon: Icons.eco,
                          label: '碳幣',
                          value: carbonCoins,
                          color: AppColors.greenAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.ceramic),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MonthlyStat(
                  label: '本月參與',
                  value: '${participation.actionCount} 次',
                ),
              ),
              Expanded(
                child: _MonthlyStat(label: '本月預計碳幣', value: '+$projectedCoins'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => RewardCard.show(context),
                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                label: const Text('本月結算'),
                style: FilledButton.styleFrom(
                  foregroundColor: AppColors.starbucksGreen,
                  backgroundColor: AppColors.greenLight,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance({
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
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text(label, style: textTheme.labelSmall),
        const SizedBox(width: 4),
        // 數值變動時以數字滾動呈現
        TweenAnimationBuilder<int>(
          tween: IntTween(end: value),
          duration: const Duration(milliseconds: 500),
          builder: (context, v, _) => Text(
            '$v',
            style: textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthlyStat extends StatelessWidget {
  const _MonthlyStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.titleSmall?.copyWith(
            color: AppColors.starbucksGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
