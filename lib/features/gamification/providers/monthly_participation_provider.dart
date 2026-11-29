import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'gamification_config_provider.dart';

/// 本月參與量（模擬資料）。月結算依參與量發碳幣，而非減碳量（2.1 [D2]）。
class MonthlyParticipation {
  const MonthlyParticipation({
    required this.attributions,
    required this.ecoAgentOnlineDays,
    required this.manualUploads,
  });

  /// 歸戶筆數（垃圾投入、差旅登錄等）
  final int attributions;

  /// Eco-Agent 在線天數
  final int ecoAgentOnlineDays;

  /// 手動上傳次數（用紙量等）
  final int manualUploads;

  /// 本月參與次數：使用者主動完成的歸戶與上傳
  int get actionCount => attributions + manualUploads;

  MonthlyParticipation copyWith({
    int? attributions,
    int? ecoAgentOnlineDays,
    int? manualUploads,
  }) {
    return MonthlyParticipation(
      attributions: attributions ?? this.attributions,
      ecoAgentOnlineDays: ecoAgentOnlineDays ?? this.ecoAgentOnlineDays,
      manualUploads: manualUploads ?? this.manualUploads,
    );
  }
}

class MonthlyParticipationNotifier extends Notifier<MonthlyParticipation> {
  @override
  MonthlyParticipation build() => const MonthlyParticipation(
    attributions: 18,
    ecoAgentOnlineDays: 12,
    manualUploads: 3,
  );

  void recordAttribution() =>
      state = state.copyWith(attributions: state.attributions + 1);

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
