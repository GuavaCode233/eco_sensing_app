/// 點數變動來源
enum PointsSource {
  task('任務'),
  creature('小生物'),
  share('分享'),
  leaderboard('排行榜'),
  exchange('兌換碳幣'),
  shop('商店購買'),
  creatureUpgrade('小生物升級');

  const PointsSource(this.label);
  final String label;
}

/// 一筆點數流水。[points] 為正表示獲得、為負表示花費。
/// 兌換碳幣時 [carbonCoins] 記錄同時入帳的碳幣數。
class PointsTransaction {
  const PointsTransaction({
    required this.id,
    required this.source,
    required this.points,
    required this.description,
    required this.createdAt,
    this.carbonCoins = 0,
  });

  final String id;
  final PointsSource source;
  final int points;
  final int carbonCoins;
  final String description;
  final DateTime createdAt;

  bool get isEarning => points > 0;
}
