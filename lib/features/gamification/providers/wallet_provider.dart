import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/points_transaction.dart';
import 'gamification_config_provider.dart';

const _uuid = Uuid();

/// 錢包狀態：點數、碳幣與點數流水（新到舊）
class WalletState {
  const WalletState({
    required this.points,
    required this.carbonCoins,
    required this.transactions,
  });

  final int points;
  final int carbonCoins;
  final List<PointsTransaction> transactions;

  /// [now] 所在月份已兌換的碳幣數
  int carbonCoinsExchangedInMonth(DateTime now) => transactions
      .where(
        (t) =>
            t.source == PointsSource.exchange &&
            t.createdAt.year == now.year &&
            t.createdAt.month == now.month,
      )
      .fold(0, (sum, t) => sum + t.carbonCoins);

  /// [now] 所在月份獲得的點數（只計正向流水）
  int pointsEarnedInMonth(DateTime now) => transactions
      .where(
        (t) =>
            t.isEarning &&
            t.createdAt.year == now.year &&
            t.createdAt.month == now.month,
      )
      .fold(0, (sum, t) => sum + t.points);

  /// [now] 當天已領取的分享獎勵次數
  int shareRewardsOnDay(DateTime now) => transactions
      .where(
        (t) =>
            t.source == PointsSource.share &&
            t.createdAt.year == now.year &&
            t.createdAt.month == now.month &&
            t.createdAt.day == now.day,
      )
      .length;

  WalletState copyWith({
    int? points,
    int? carbonCoins,
    List<PointsTransaction>? transactions,
  }) {
    return WalletState(
      points: points ?? this.points,
      carbonCoins: carbonCoins ?? this.carbonCoins,
      transactions: transactions ?? this.transactions,
    );
  }
}

/// 點數錢包（模擬資料，存在記憶體，重開 App 會重置）
class WalletNotifier extends Notifier<WalletState> {
  @override
  WalletState build() {
    final now = DateTime.now();
    PointsTransaction seed(
      PointsSource source,
      int points,
      String description,
      Duration ago, {
      int carbonCoins = 0,
    }) => PointsTransaction(
      id: _uuid.v4(),
      source: source,
      points: points,
      carbonCoins: carbonCoins,
      description: description,
      createdAt: now.subtract(ago),
    );

    return WalletState(
      points: 860,
      carbonCoins: 1250,
      transactions: [
        seed(PointsSource.creature, 40, '小芽產出收取', const Duration(hours: 5)),
        seed(PointsSource.task, 20, '歸戶投入垃圾', const Duration(hours: 26)),
        seed(
          PointsSource.exchange,
          -300,
          '點數換碳幣',
          const Duration(days: 2),
          carbonCoins: 3,
        ),
        seed(PointsSource.task, 30, '掃描登錄出差', const Duration(days: 3)),
      ],
    );
  }

  /// 獲得點數並寫入流水
  void earn({
    required int points,
    required PointsSource source,
    required String description,
  }) {
    if (points <= 0) return;
    _record(points: points, source: source, description: description);
  }

  /// 花費點數；餘額不足時回傳 false 且不變動
  bool spend({
    required int points,
    required PointsSource source,
    required String description,
  }) {
    if (points <= 0 || state.points < points) return false;
    _record(points: -points, source: source, description: description);
    return true;
  }

  /// 本月剩餘可兌換的碳幣數
  int remainingMonthlyExchange([DateTime? now]) {
    final cap = ref.read(gamificationConfigProvider).monthlyCarbonCoinCap;
    final used = state.carbonCoinsExchangedInMonth(now ?? DateTime.now());
    return (cap - used).clamp(0, cap);
  }

  /// 依固定匯率把點數換成 [coins] 枚碳幣；
  /// 點數不足或超過本月上限時回傳 false 且不變動
  bool exchangeToCarbonCoins(int coins) {
    if (coins <= 0 || coins > remainingMonthlyExchange()) return false;
    final cost =
        coins * ref.read(gamificationConfigProvider).pointsPerCarbonCoin;
    if (state.points < cost) return false;
    _record(
      points: -cost,
      carbonCoins: coins,
      source: PointsSource.exchange,
      description: '點數換碳幣',
    );
    return true;
  }

  /// 分享後發點數；已達每日上限時回傳 0 且不變動，否則回傳獲得的點數
  int rewardShare() {
    final config = ref.read(gamificationConfigProvider);
    if (state.shareRewardsOnDay(DateTime.now()) >= config.shareDailyLimit) {
      return 0;
    }
    _record(
      points: config.sharePoints,
      source: PointsSource.share,
      description: '分享參與卡片',
    );
    return config.sharePoints;
  }

  /// 直接發放碳幣（例如月結算依參與量發放），不經點數
  void grantCarbonCoins(int coins) {
    if (coins <= 0) return;
    state = state.copyWith(carbonCoins: state.carbonCoins + coins);
  }

  void _record({
    required int points,
    required PointsSource source,
    required String description,
    int carbonCoins = 0,
  }) {
    final tx = PointsTransaction(
      id: _uuid.v4(),
      source: source,
      points: points,
      carbonCoins: carbonCoins,
      description: description,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      points: state.points + points,
      carbonCoins: state.carbonCoins + carbonCoins,
      transactions: [tx, ...state.transactions],
    );
  }
}

final walletProvider = NotifierProvider<WalletNotifier, WalletState>(
  WalletNotifier.new,
);
