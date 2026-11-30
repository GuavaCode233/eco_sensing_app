import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import '../../../models/creature.dart';
import '../../../providers/creature_provider.dart';
import 'widgets/creature_accumulation_card.dart';
import 'widgets/creature_roster.dart';
import 'widgets/creature_showcase_card.dart';
import 'widgets/creature_upgrade_card.dart';

/// i減碳「小生物」分頁：展示、累積收取、升級與持有清單
///
/// 每秒重建一次，讓累積條隨時間前進（到離線上限即停止）。
class CreatureTab extends ConsumerStatefulWidget {
  const CreatureTab({super.key});

  @override
  ConsumerState<CreatureTab> createState() => _CreatureTabState();
}

class _CreatureTabState extends ConsumerState<CreatureTab> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(creatureProvider);
    final active = state.active;
    final now = DateTime.now();

    return CustomScrollView(
      key: const PageStorageKey('i-reduce-creature-tab'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          sliver: SliverList.list(
            children: [
              CreatureShowcaseCard(creature: active),
              const SizedBox(height: 12),
              CreatureAccumulationCard(
                creature: active,
                now: now,
                onCollect: () => _collect(active),
              ),
              const SizedBox(height: 12),
              CreatureUpgradeCard(
                creature: active,
                onUpgrade: () => _upgrade(active),
              ),
              const SizedBox(height: 20),
              Text(
                '我的小生物',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              CreatureRoster(
                creatures: state.creatures,
                activeId: state.activeId,
                now: now,
                onSelect: (id) =>
                    ref.read(creatureProvider.notifier).setActive(id),
              ),
              const SizedBox(height: 12),
              const _MechanicNote(),
            ],
          ),
        ),
      ],
    );
  }

  void _collect(Creature creature) {
    final points = ref.read(creatureProvider.notifier).collect(creature.id);
    if (points <= 0) return;
    _showSnackBar('${creature.name}收取 +$points 點');
  }

  void _upgrade(Creature creature) {
    final ok = ref.read(creatureProvider.notifier).upgrade(creature.id);
    _showSnackBar(
      ok ? '${creature.name}升到 Lv.${creature.level + 1}，產出提高了！' : '點數不足，無法升級',
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

/// 機制說明：產出依時間累積、有離線上限，點數可升級或至商店使用
class _MechanicNote extends StatelessWidget {
  const _MechanicNote();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      color: AppColors.goldLightest,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '小生物會隨時間累積點數，離線累積有上限，記得回來收取。'
              '稀有度與等級越高，產出越多。',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
