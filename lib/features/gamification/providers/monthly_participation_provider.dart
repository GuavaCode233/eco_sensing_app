import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gamification_config_provider.dart';

/// 本月參與量（模擬資料）。月結算依參與量發碳幣，而非減碳量（2.1 [D2]）。
class MonthlyParticipation {
  const MonthlyParticipation({
    required this.wasteAttributions,
    required this.travelAttributions,
    required this.ecoAgentOnlineDays,
    required this.manualUploads,
    required this.activeDays,
    required this.workdays,
  });

  /// 廢棄物模組歸戶筆數（垃圾投入）
  final int wasteAttributions;

  /// 差旅模組歸戶筆數（掃描登錄出差）
  final int travelAttributions;

  /// Eco-Agent 在線天數
  final int ecoAgentOnlineDays;

  /// 手動上傳次數（用紙量等）
  final int manualUploads;

  /// 本月有參與的天數（示意）
  final int activeDays;

  /// 本月工作日數（示意）
  final int workdays;

  /// 歸戶筆數（各模組加總）
  int get attributions => wasteAttributions + travelAttributions;

  /// 本月參與次數：使用者主動完成的歸戶與上傳
  int get actionCount => attributions + manualUploads;

  /// 參與率：有參與的天數 / 工作日
  double get participationRate =>
      workdays == 0 ? 0 : (activeDays / workdays).clamp(0.0, 1.0);

  MonthlyParticipation copyWith({
    int? wasteAttributions,
    int? travelAttributions,
    int? ecoAgentOnlineDays,
    int? manualUploads,
    int? activeDays,
  }) {
    return MonthlyParticipation(
      wasteAttributions: wasteAttributions ?? this.wasteAttributions,
      travelAttributions: travelAttributions ?? this.travelAttributions,
      ecoAgentOnlineDays: ecoAgentOnlineDays ?? this.ecoAgentOnlineDays,
      manualUploads: manualUploads ?? this.manualUploads,
      activeDays: activeDays ?? this.activeDays,
      workdays: workdays,
    );
  }
}

class MonthlyParticipationNotifier extends Notifier<MonthlyParticipation> {
  @override
  MonthlyParticipation build() => const MonthlyParticipation(
    wasteAttributions: 12,
    travelAttributions: 6,
    ecoAgentOnlineDays: 12,
    manualUploads: 3,
    activeDays: 14,
    workdays: 21,
  );

  /// 記一筆歸戶；[category] 為任務類別，「差旅」計入差旅模組，其餘計入廢棄物
  void recordAttribution(String category) => state = category == '差旅'
      ? state.copyWith(travelAttributions: state.travelAttributions + 1)
      : state.copyWith(wasteAttributions: state.wasteAttributions + 1);

  void recordManualUpload() =>
      state = state.copyWith(manualUploads: state.manualUploads + 1);

  void recordEcoAgentOnlineDay() =>
      state = state.copyWith(ecoAgentOnlineDays: state.ecoAgentOnlineDays + 1);
}

final monthlyParticipationProvider =
    NotifierProvider<MonthlyParticipationNotifier, MonthlyParticipation>(
      MonthlyParticipationNotifier.new,
    );

/// 本月預計發放碳幣（依綜合參與分換算，示意）。
///
/// 刻意直接 watch 來源 provider，不串接另一個衍生 provider：Riverpod 3 在
/// 頁面被其他路由蓋住時會暫停訂閱、回來時於 build 中恢復，衍生之上再衍生
/// 會在 build 期間觸發刷新而 assert（setState() called during build）。
final projectedMonthlyCarbonCoinsProvider = Provider<int>((ref) {
  final p = ref.watch(monthlyParticipationProvider);
  final config = ref.watch(gamificationConfigProvider);
  final score = config.participationScore(
    attributions: p.attributions,
    ecoAgentOnlineDays: p.ecoAgentOnlineDays,
    manualUploads: p.manualUploads,
  );
  return score ~/ config.participationScorePerCarbonCoin;
});
