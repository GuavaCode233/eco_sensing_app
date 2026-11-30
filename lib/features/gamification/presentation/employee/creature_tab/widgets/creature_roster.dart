import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../../../../models/creature.dart';
import '../../../../models/shop_item.dart';
import '../../../../providers/creature_provider.dart';
import 'rarity_chip.dart';

/// 持有清單：點選切換展示中的小生物
class CreatureRoster extends ConsumerWidget {
  const CreatureRoster({
    super.key,
    required this.creatures,
    required this.activeId,
    required this.now,
    required this.onSelect,
  });

  final List<Creature> creatures;
  final String activeId;
  final DateTime now;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(creatureProvider.notifier);

    return Row(
      children: [
        for (var i = 0; i < creatures.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _RosterTile(
              creature: creatures[i],
              active: creatures[i].id == activeId,
              pending: notifier.pendingPointsOf(creatures[i], now),
              full: notifier.isFullOf(creatures[i], now),
              onTap: () => onSelect(creatures[i].id),
            ),
          ),
        ],
      ],
    );
  }
}

class _RosterTile extends StatelessWidget {
  const _RosterTile({
    required this.creature,
    required this.active,
    required this.pending,
    required this.full,
    required this.onTap,
  });

  final Creature creature;
  final bool active;
  final int pending;
  final bool full;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final outfit = creatureOutfitEmoji(creature.outfitItemId);

    return Material(
      color: active ? AppColors.greenLight : AppColors.white,
      borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
            border: Border.all(
              color: active ? AppColors.greenAccent : AppColors.ceramic,
              width: active ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Text(
                    creature.stageEmoji,
                    style: const TextStyle(fontSize: 36),
                  ),
                  if (outfit != null)
                    Positioned(
                      top: -10,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Text(
                          outfit,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  if (full)
                    const Positioned(
                      right: -6,
                      top: -4,
                      child: Icon(
                        Icons.notifications_active,
                        size: 16,
                        color: AppColors.gold,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                creature.name,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              RarityChip(rarity: creature.rarity),
              const SizedBox(height: 4),
              Text(
                'Lv.${creature.level}・+$pending',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                active ? '展示中' : '點選展示',
                style: textTheme.labelSmall?.copyWith(
                  color: active
                      ? AppColors.starbucksGreen
                      : AppColors.textSecondary,
                  fontWeight: active ? FontWeight.w700 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
