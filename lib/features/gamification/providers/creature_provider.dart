import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/creature.dart';
import '../models/points_transaction.dart';
import 'gamification_config_provider.dart';
import 'wallet_provider.dart';

/// 持有的小生物與目前展示的一隻
class CreatureState {
  const CreatureState({required this.creatures, required this.activeId});

  final List<Creature> creatures;
  final String activeId;

  Creature get active => creatures.firstWhere((c) => c.id == activeId);

  CreatureState copyWith({List<Creature>? creatures, String? activeId}) {
    return CreatureState(
      creatures: creatures ?? this.creatures,
      activeId: activeId ?? this.activeId,
    );
  }
}

/// 小生物養成（模擬資料，存在記憶體，重開 App 會重置）
class CreatureNotifier extends Notifier<CreatureState> {
  GamificationConfig get _config => ref.read(gamificationConfigProvider);

  @override
  CreatureState build() {
    final now = DateTime.now();
    return CreatureState(
      activeId: 'sprout',
      creatures: [
        Creature(
          id: 'sprout',
          name: '小芽',
          species: CreatureSpecies.sprout,
          rarity: CreatureRarity.common,
          level: 4,
          lastCollectedAt: now.subtract(const Duration(hours: 3)),
          outfitItemId: 'outfit_top_hat',
        ),
        Creature(
          id: 'hedgehog',
          name: '刺刺',
          species: CreatureSpecies.hedgehog,
          rarity: CreatureRarity.rare,
          level: 2,
          lastCollectedAt: now.subtract(const Duration(hours: 9)),
        ),
        Creature(
          id: 'turtle',
          name: '慢慢',
          species: CreatureSpecies.turtle,
          rarity: CreatureRarity.epic,
          level: 1,
          lastCollectedAt: now.subtract(const Duration(minutes: 40)),
        ),
      ],
    );
  }

  /// 每小時產出點數（依集中配置計算）
  int pointsPerHourOf(Creature creature) => creature.pointsPerHour(
    basePerHour: _config.creatureBasePointsPerHour,
    ratePerLevel: _config.creatureRatePerLevel,
  );

  /// 截至 [now] 可收取的點數
  int pendingPointsOf(Creature creature, DateTime now) =>
      creature.pendingPoints(
        now: now,
        pointsPerHour: pointsPerHourOf(creature),
        capHours: _config.creatureOfflineCapHours,
      );

  /// 是否已達離線累積上限（到上限即停止累積）
  bool isFullOf(Creature creature, DateTime now) =>
      creature.isFull(now: now, capHours: _config.creatureOfflineCapHours);

  /// 升到下一級所需點數
  int upgradeCostOf(Creature creature) =>
      _config.creatureUpgradeBaseCost * creature.level;

  void setActive(String id) {
    if (state.creatures.any((c) => c.id == id)) {
      state = state.copyWith(activeId: id);
    }
  }

  /// 收取累積點數入帳，回傳收取的點數
  int collect(String id) {
    final creature = _find(id);
    if (creature == null) return 0;
    final now = DateTime.now();
    final points = pendingPointsOf(creature, now);
    if (points <= 0) return 0;
    ref
        .read(walletProvider.notifier)
        .earn(
          points: points,
          source: PointsSource.creature,
          description: '${creature.name}產出收取',
        );
    _replace(creature.copyWith(lastCollectedAt: now));
    return points;
  }

  /// 花點數升級；點數不足時回傳 false
  bool upgrade(String id) {
    final creature = _find(id);
    if (creature == null) return false;
    final ok = ref
        .read(walletProvider.notifier)
        .spend(
          points: upgradeCostOf(creature),
          source: PointsSource.creatureUpgrade,
          description: '${creature.name}升到 Lv.${creature.level + 1}',
        );
    if (ok) _replace(creature.copyWith(level: creature.level + 1));
    return ok;
  }

  /// 裝備服裝；[outfitItemId] 為 null 表示卸下
  void setOutfit(String id, String? outfitItemId) {
    final creature = _find(id);
    if (creature == null) return;
    _replace(
      creature.copyWith(
        outfitItemId: outfitItemId,
        clearOutfit: outfitItemId == null,
      ),
    );
  }

  Creature? _find(String id) {
    for (final c in state.creatures) {
      if (c.id == id) return c;
    }
    return null;
  }

  void _replace(Creature updated) {
    state = state.copyWith(
      creatures: [
        for (final c in state.creatures) c.id == updated.id ? updated : c,
      ],
    );
  }
}

final creatureProvider = NotifierProvider<CreatureNotifier, CreatureState>(
  CreatureNotifier.new,
);
