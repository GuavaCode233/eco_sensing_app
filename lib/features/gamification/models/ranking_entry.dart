/// 排行榜條目：所有部門同一指標「綜合參與分」（2.1 [D2] 獎勵綁參與）
class RankingEntry {
  const RankingEntry({
    required this.rank,
    required this.name,
    required this.department,
    required this.attributions,
    required this.ecoAgentOnlineDays,
    required this.manualUploads,
    required this.score,
    required this.avatarInitials,
    this.medal,
    this.isCurrentUser = false,
  });

  final int rank;
  final String name;
  final String department;

  /// 綜合參與分的組成
  final int attributions; // 歸戶筆數
  final int ecoAgentOnlineDays; // Eco-Agent 在線天數
  final int manualUploads; // 手動上傳次數

  /// 綜合參與分（依集中配置的權重計算）
  final int score;
  final String avatarInitials; // 頭像首字母
  final int? medal; // 獎章等級：1=金、2=銀、3=銅
  final bool isCurrentUser;
}
