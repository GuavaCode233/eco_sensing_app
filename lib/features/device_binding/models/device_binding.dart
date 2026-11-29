/// `GET /api/agent/device-bindings` 的一筆：本人綁定過的一台 Eco-Agent 電腦。
///
/// 後端目前沒有裝置名稱欄位，只能以 [boundAt] / [lastSeen] 區分。
class DeviceBinding {
  const DeviceBinding({
    required this.id,
    required this.deviceId,
    required this.status,
    required this.boundAt,
    this.lastSeen,
    this.revokedAt,
  });

  final String id;
  final String deviceId;
  final DeviceBindingStatus status;
  final DateTime boundAt;
  final DateTime? lastSeen;
  final DateTime? revokedAt;

  bool get isActive => status == DeviceBindingStatus.active;

  factory DeviceBinding.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final deviceId = json['device_id'];
    final boundAt = _parseDate(json['bound_at']);
    if (id is! String || deviceId is! String || boundAt == null) {
      throw const FormatException('device binding 欄位不完整');
    }
    return DeviceBinding(
      id: id,
      deviceId: deviceId,
      status: json['status'] == 'active'
          ? DeviceBindingStatus.active
          : DeviceBindingStatus.revoked,
      boundAt: boundAt,
      lastSeen: _parseDate(json['last_seen']),
      revokedAt: _parseDate(json['revoked_at']),
    );
  }

  static DateTime? _parseDate(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;
}

enum DeviceBindingStatus { active, revoked }
