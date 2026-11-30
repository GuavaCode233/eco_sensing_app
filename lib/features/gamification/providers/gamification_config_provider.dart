import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 遊戲化集中配置（對應 context 5.2 集中配置）。
///
/// 所有數值皆為「示意值」，機制未經實測；未來可改為從後端取得。
class GamificationConfig {
  const GamificationConfig({
    this.expPerLevel = 500,
    this.pointsPerCarbonCoin = 100,
    this.monthlyCarbonCoinCap = 20,
    this.creatureBasePointsPerHour = 5,
    this.creatureOfflineCapHours = 8,
    this.creatureUpgradeBaseCost = 200,
    this.creatureRatePerLevel = 1,
    this.weightAttribution = 1,
    this.weightEcoAgentOnlineDay = 2,
    this.weightManualUpload = 1,
    this.participationScorePerCarbonCoin = 2,
    this.leaderboardRewardPoints = const [300, 200, 100],
    this.sharePoints = 10,
    this.shareDailyLimit = 3,
  });

  /// 每級所需 EXP
  final int expPerLevel;

  /// 點數換碳幣匯率：多少點 = 1 碳幣
  final int pointsPerCarbonCoin;

  /// 每月最多可兌換的碳幣數（1.7 [D2]）
  final int monthlyCarbonCoinCap;

  /// 小生物基礎產出（點／小時），再乘上稀有度倍率
  final int creatureBasePointsPerHour;

  /// 小生物離線累積上限（小時）
  final int creatureOfflineCapHours;

  /// 小生物升級花費 = 基礎花費 × 目前等級
  final int creatureUpgradeBaseCost;

  /// 小生物每升一級增加的產出（點／小時）
  final int creatureRatePerLevel;

  /// 綜合參與分權重
  final int weightAttribution; // 歸戶筆數
  final int weightEcoAgentOnlineDay; // Eco-Agent 在線天數
  final int weightManualUpload; // 手動上傳次數

  /// 月結算：每多少綜合參與分發 1 碳幣（依參與量發放，2.1 [D2]）
  final int participationScorePerCarbonCoin;

  /// 排行榜前三名獎勵點數（依名次）
  final List<int> leaderboardRewardPoints;

  /// 每次分享獲得的點數
  final int sharePoints;

  /// 每日分享獎勵次數上限
  final int shareDailyLimit;

  /// 由累計 EXP 推算等級（Lv.1 起算）
  int levelForExp(int totalExp) => (totalExp ~/ expPerLevel) + 1;

  /// 本級已累積的 EXP
  int expIntoLevel(int totalExp) => totalExp % expPerLevel;

  /// 綜合參與分
  int participationScore({
    required int attributions,
    required int ecoAgentOnlineDays,
    required int manualUploads,
  }) =>
      attributions * weightAttribution +
      ecoAgentOnlineDays * weightEcoAgentOnlineDay +
      manualUploads * weightManualUpload;
}

final gamificationConfigProvider = Provider<GamificationConfig>(
  (ref) => const GamificationConfig(),
);
