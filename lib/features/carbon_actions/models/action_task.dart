/// 任務完成時計入的本月參與類型（月結算依參與量發碳幣，2.1 [D2]）
enum ParticipationKind {
  /// 歸戶一筆事件（垃圾投入、差旅登錄等）
  attribution,

  /// Eco-Agent 當日在線上傳
  ecoAgentOnline,

  /// 手動上傳（用紙量等）
  manualUpload,

  /// 不計入參與量（如清空雲端垃圾桶，只給 EXP／點數）
  none,
}

/// 任務在卡片上的互動方式
enum TaskInteraction {
  /// 跳轉到掃描頁（垃圾桶感應、差旅單據）
  scan,

  /// 跳轉到手動上傳頁（用紙量）
  manualUpload,

  /// 顯示 Eco-Agent 今日在線時間進度，達標自動完成
  uptimeProgress,

  /// 顯示雲端垃圾桶可清除量，清空後由 Eco-Agent 上傳確認
  cloudTrash,
}

/// i減碳參與任務模型（對齊 1.7「完成碳盤查任務」）。
/// 回饋綁參與而非減碳量，故不帶預估減碳量。
class ActionTask {
  final int id;
  final String icon; // Material icon name
  final String title; // 任務名稱
  final String description; // 任務描述
  final String explanation; // 任務說明（pop-up用）
  final String category; // 任務類別：差旅、廢棄物、數位、辦公
  final int exp; // 可獲得經驗值
  final int points; // 可獲得點數
  final ParticipationKind participation; // 完成時計入的參與類型
  final TaskInteraction interaction; // 卡片上的互動方式

  const ActionTask({
    required this.id,
    required this.icon,
    required this.title,
    required this.description,
    required this.explanation,
    required this.category,
    required this.exp,
    required this.points,
    required this.participation,
    required this.interaction,
  });
}
