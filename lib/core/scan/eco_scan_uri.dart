/// 全系統 QR / NFC 統一 URI（v33 §4.5）：`ecosensing://<host>?...`。
///
/// 解析後依 host 分流成型別化的動作；新增 host（例如垃圾桶）時在
/// [parseEcoScan] 的 switch 加一個分支即可，呼叫端以 `switch` 窮舉處理。
sealed class EcoScanAction {
  const EcoScanAction();
}

/// `ecosensing://bind?code=<code>`：綁定 Eco-Agent 電腦（§4.4.2）。
class BindAction extends EcoScanAction {
  const BindAction(this.code);

  final String code;

  @override
  bool operator ==(Object other) => other is BindAction && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'BindAction($code)';
}

/// 不是 Eco-Sensing 的 QR、未知 host，或必要參數缺漏。不應送出任何請求。
class UnrecognizedScan extends EcoScanAction {
  const UnrecognizedScan(this.raw);

  final String raw;

  @override
  bool operator ==(Object other) =>
      other is UnrecognizedScan && other.raw == raw;

  @override
  int get hashCode => raw.hashCode;

  @override
  String toString() => 'UnrecognizedScan($raw)';
}

const ecoScanScheme = 'ecosensing';

EcoScanAction parseEcoScan(String raw) {
  final text = raw.trim();
  final Uri uri;
  try {
    uri = Uri.parse(text);
  } on FormatException {
    return UnrecognizedScan(raw);
  }
  if (uri.scheme.toLowerCase() != ecoScanScheme) {
    return UnrecognizedScan(raw);
  }

  switch (uri.host.toLowerCase()) {
    case 'bind':
      final String? code;
      try {
        code = uri.queryParameters['code']?.trim();
      } on Object {
        // 參數含不合法的百分比編碼。
        return UnrecognizedScan(raw);
      }
      if (code == null || code.isEmpty) return UnrecognizedScan(raw);
      return BindAction(code);
    // 其他 host（例如垃圾桶）在此新增分支。
    default:
      return UnrecognizedScan(raw);
  }
}
