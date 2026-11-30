import 'dart:math' as math;

/// 小生物種類
enum CreatureSpecies {
  /// 植物系：依等級成長 🌱 → 🌿 → 🌳
  sprout('小芽', ['🌱', '🌿', '🌳']),
  hedgehog('刺蝟', ['🦔']),
  turtle('海龜', ['🐢']);

  const CreatureSpecies(this.label, this.stageEmojis);
  final String label;
  final List<String> stageEmojis;
}

/// 稀有度，倍率乘在基礎產出上
enum CreatureRarity {
  common('普通', 1.0),
  rare('稀有', 1.5),
  epic('史詩', 2.0);

  const CreatureRarity(this.label, this.rateMultiplier);
  final String label;
  final double rateMultiplier;
}

class Creature {
  const Creature({
    required this.id,
    required this.name,
    required this.species,
    required this.rarity,
    required this.level,
    required this.lastCollectedAt,
    this.outfitItemId,
  });

  final String id;
  final String name;
  final CreatureSpecies species;
  final CreatureRarity rarity;
  final int level;
  final DateTime lastCollectedAt;

  /// 裝備中的服裝（對應 ShopItem.id），null 表示未裝備
  final String? outfitItemId;

  /// 成長階段 emoji：每 3 級進一階，最多到最後一階
  String get stageEmoji {
    final stages = species.stageEmojis;
    return stages[math.min((level - 1) ~/ 3, stages.length - 1)];
  }

  /// 每小時產出點數
  int pointsPerHour({required int basePerHour, required int ratePerLevel}) =>
      ((basePerHour + (level - 1) * ratePerLevel) * rarity.rateMultiplier)
          .round();

  /// 截至 [now] 可收取的點數，累積時間不超過 [capHours]
  int pendingPoints({
    required DateTime now,
    required int pointsPerHour,
    required int capHours,
  }) {
    final elapsed = now.difference(lastCollectedAt);
    final capped = elapsed > Duration(hours: capHours)
        ? Duration(hours: capHours)
        : elapsed;
    if (capped.isNegative) return 0;
    return (capped.inSeconds * pointsPerHour) ~/ Duration.secondsPerHour;
  }

  /// 是否已達離線累積上限
  bool isFull({required DateTime now, required int capHours}) =>
      now.difference(lastCollectedAt) >= Duration(hours: capHours);

  Creature copyWith({
    String? name,
    int? level,
    DateTime? lastCollectedAt,
    String? outfitItemId,
    bool clearOutfit = false,
  }) {
    return Creature(
      id: id,
      name: name ?? this.name,
      species: species,
      rarity: rarity,
      level: level ?? this.level,
      lastCollectedAt: lastCollectedAt ?? this.lastCollectedAt,
      outfitItemId: clearOutfit ? null : (outfitItemId ?? this.outfitItemId),
    );
  }
}
