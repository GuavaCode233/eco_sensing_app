import 'package:eco_sensing_app/features/user/providers/current_user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ranking_entry.dart';
import 'gamification_config_provider.dart';
import 'monthly_participation_provider.dart';

/// 部門清單
const departments = ['業務部', '研發部', '人資部', '行銷部', '物流部'];

/// 當前選中的部門 provider
final selectedDepartmentProvider =
    NotifierProvider<SelectedDepartmentNotifier, String>(
      SelectedDepartmentNotifier.new,
    );

/// 部門選擇狀態管理器
class SelectedDepartmentNotifier extends Notifier<String> {
  @override
  String build() => '業務部'; // 預設選擇業務部

  /// 切換部門
  void selectDepartment(String department) {
    if (departments.contains(department)) {
      state = department;
    }
  }
}

/// 同事的本月參與量（模擬資料）：(姓名, 頭像字, 歸戶筆數, 在線天數, 手動上傳)
const _colleagues = <String, List<(String, String, int, int, int)>>{
  '業務部': [
    ('林佑佑', 'U1', 22, 15, 4),
    ('張阿純', 'CH', 20, 14, 2),
    ('林波妞', 'PN', 15, 10, 2),
    ('王小明', 'WX', 10, 9, 1),
  ],
  '研發部': [
    ('李騰宇', 'LT', 19, 20, 1),
    ('張三豐', 'ZS', 14, 13, 3),
    ('吳建宏', 'WJ', 9, 11, 0),
  ],
  '人資部': [
    ('劉詩語', 'LS', 16, 18, 8),
    ('陳美玲', 'CM', 12, 15, 5),
    ('黃志明', 'HZ', 8, 10, 4),
  ],
  '行銷部': [
    ('郭曉曼', 'GX', 25, 16, 3),
    ('余品樂', 'YP', 11, 12, 2),
    ('蔡依婷', 'CY', 7, 8, 1),
  ],
  '物流部': [
    ('保安東', 'BA', 17, 19, 2),
    ('黎家樂', 'LJ', 15, 14, 4),
    ('周子豪', 'ZH', 10, 9, 2),
  ],
};

/// 各部門排行（依綜合參與分排序）。
///
/// 目前使用者的參與量取自 [monthlyParticipationProvider]，完成任務後排名會跟著變。
/// 直接 watch 來源 provider、不串接衍生 provider（見 projectedMonthlyCarbonCoinsProvider 說明）。
final departmentRankingsProvider = Provider.family<List<RankingEntry>, String>((
  ref,
  department,
) {
  final config = ref.watch(gamificationConfigProvider);
  final me = ref.watch(monthlyParticipationProvider);

  final raw = <(String, String, int, int, int, bool)>[
    for (final c in _colleagues[department] ?? const [])
      (c.$1, c.$2, c.$3, c.$4, c.$5, false),
    (
      ref.watch(currentUserProvider.select((u) => u.displayName)),
      currentUserAvatarInitials,
      me.attributions,
      me.ecoAgentOnlineDays,
      me.manualUploads,
      true,
    ),
  ];

  int scoreOf((String, String, int, int, int, bool) r) =>
      config.participationScore(
        attributions: r.$3,
        ecoAgentOnlineDays: r.$4,
        manualUploads: r.$5,
      );

  // 同分時目前使用者排在後面，避免示意資料看起來偏袒自己
  raw.sort((a, b) {
    final byScore = scoreOf(b).compareTo(scoreOf(a));
    if (byScore != 0) return byScore;
    return (a.$6 ? 1 : 0).compareTo(b.$6 ? 1 : 0);
  });

  return [
    for (var i = 0; i < raw.length; i++)
      RankingEntry(
        rank: i + 1,
        name: raw[i].$1,
        department: department,
        avatarInitials: raw[i].$2,
        attributions: raw[i].$3,
        ecoAgentOnlineDays: raw[i].$4,
        manualUploads: raw[i].$5,
        score: scoreOf(raw[i]),
        medal: i < 3 ? i + 1 : null,
        isCurrentUser: raw[i].$6,
      ),
  ];
});

/// 從排行中找出目前使用者；不另設衍生 provider，避免 Riverpod 3 的 build 期間刷新
RankingEntry? currentUserIn(List<RankingEntry> rankings) {
  for (final entry in rankings) {
    if (entry.isCurrentUser) return entry;
  }
  return null;
}
