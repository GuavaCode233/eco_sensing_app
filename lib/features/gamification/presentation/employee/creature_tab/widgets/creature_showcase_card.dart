import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import '../../../../models/creature.dart';
import '../../../../models/shop_item.dart';
import '../../../../providers/creature_provider.dart';
import '../../shared/widgets/creature_avatar.dart';
import 'rarity_chip.dart';

/// 展示中的小生物：成長階段與服裝，並循環播放環保動作（種樹、回收）
class CreatureShowcaseCard extends ConsumerWidget {
  const CreatureShowcaseCard({super.key, required this.creature});

  final Creature creature;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.read(creatureProvider.notifier).pointsPerHourOf(creature);
    final textTheme = Theme.of(context).textTheme;
    final stages = creature.species.stageEmojis;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppDecorations.cardRadius),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE8F4EF), AppColors.greenLight],
              ),
            ),
            child: _EcoActionStage(
              key: ValueKey(creature.id),
              emoji: creature.stageEmoji,
              accessoryEmoji: creatureOutfitEmoji(creature.outfitItemId),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      creature.name,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    RarityChip(rarity: creature.rarity),
                    const Spacer(),
                    Text(
                      'Lv.${creature.level}',
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.starbucksGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${creature.species.label}・產出 $rate 點／小時'
                  '（稀有度 ×${creature.rarity.rateMultiplier}）',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (stages.length > 1) ...[
                  const SizedBox(height: 10),
                  _GrowthStages(creature: creature),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 成長階段：每 3 級進一階
class _GrowthStages extends StatelessWidget {
  const _GrowthStages({required this.creature});

  final Creature creature;

  @override
  Widget build(BuildContext context) {
    final stages = creature.species.stageEmojis;
    final current = math.min((creature.level - 1) ~/ 3, stages.length - 1);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Text(
          '成長階段',
          style: textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(width: 8),
        for (var i = 0; i < stages.length; i++) ...[
          if (i > 0)
            Icon(
              Icons.chevron_right,
              size: 16,
              color: i <= current ? AppColors.greenAccent : AppColors.silver,
            ),
          Opacity(
            opacity: i <= current ? 1 : 0.35,
            child: Column(
              children: [
                Text(stages[i], style: const TextStyle(fontSize: 20)),
                Text(
                  'Lv.${i * 3 + 1}',
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: i == current
                        ? AppColors.starbucksGreen
                        : AppColors.textSecondary,
                    fontWeight: i == current ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// 環保動作循環動畫：前半段種樹（樹苗長大），後半段回收（回收標誌旋轉）
class _EcoActionStage extends StatefulWidget {
  const _EcoActionStage({
    super.key,
    required this.emoji,
    required this.accessoryEmoji,
  });

  final String emoji;
  final String? accessoryEmoji;

  @override
  State<_EcoActionStage> createState() => _EcoActionStageState();
}

class _EcoActionStageState extends State<_EcoActionStage>
    with SingleTickerProviderStateMixin {
  static const _cycle = Duration(seconds: 6);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _cycle,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CreatureAvatar(
          emoji: widget.emoji,
          accessoryEmoji: widget.accessoryEmoji,
          size: 72,
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              final planting = t < 0.5;
              // 每半段內的進度 0 → 1
              final local = planting ? t * 2 : (t - 0.5) * 2;
              // 淡入、停留、淡出
              final opacity = local < 0.15
                  ? local / 0.15
                  : local > 0.85
                  ? (1 - local) / 0.15
                  : 1.0;

              final Widget prop = planting
                  ? Transform.scale(
                      scale: Curves.elasticOut.transform(
                        (local / 0.6).clamp(0.0, 1.0),
                      ),
                      alignment: Alignment.bottomCenter,
                      child: Text(
                        local < 0.35 ? '🌱' : '🌳',
                        style: const TextStyle(fontSize: 36),
                      ),
                    )
                  : Transform.rotate(
                      angle: local * 2 * math.pi,
                      child: const Text('♻️', style: TextStyle(fontSize: 32)),
                    );

              return Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Stack(
                  children: [
                    Positioned(right: 48, bottom: 40, child: prop),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 10,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: AppDecorations.pillChip(
                            color: AppColors.white,
                            filled: true,
                          ),
                          child: Text(
                            planting ? '正在種樹…' : '正在做回收…',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.starbucksGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
