import 'package:flutter/material.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../../../../models/creature.dart';

extension CreatureRarityColor on CreatureRarity {
  Color get color => switch (this) {
    CreatureRarity.common => AppColors.greenAccent,
    CreatureRarity.rare => const Color(0xFF2F6FB0),
    CreatureRarity.epic => const Color(0xFF7B4FB0),
  };
}

/// 稀有度標籤
class RarityChip extends StatelessWidget {
  const RarityChip({super.key, required this.rarity});

  final CreatureRarity rarity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: AppDecorations.pillChip(color: rarity.color),
      child: Text(
        rarity.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: rarity.color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
