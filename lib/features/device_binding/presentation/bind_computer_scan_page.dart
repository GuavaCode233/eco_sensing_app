import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:eco_sensing_app/core/network/api_client.dart';
import 'package:eco_sensing_app/core/scan/eco_scan_uri.dart';
import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../data/agent_binding_api.dart';
import '../providers/device_binding_providers.dart';

/// App 內相機掃 Eco-Agent 綁定 QR（v33 §4.4.2 步驟 3–4、§4.5 [D2]）。
///
/// 掃到 `ecosensing://bind?code=` 立即送出 `POST /api/agent/bind`，不多一個
/// 確認步驟（碼效期僅 5 分鐘）；請求進行中鎖住掃碼，避免重複核銷。
/// 綁定成功時以 `true` pop。
class BindComputerScanPage extends ConsumerStatefulWidget {
  const BindComputerScanPage({super.key});

  @override
  ConsumerState<BindComputerScanPage> createState() =>
      _BindComputerScanPageState();
}

class _BindComputerScanPageState extends ConsumerState<BindComputerScanPage> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  /// 送出綁定或顯示結果期間為 true；此時忽略所有掃碼結果。
  bool _busy = false;
  bool _submitting = false;

  /// 同一個無效 QR 停留在鏡頭前時，避免提示連發。
  String? _lastRejectedRaw;
  DateTime? _lastRejectedAt;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_busy) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.isNotEmpty, orElse: () => null);
    if (raw == null) return;

    switch (parseEcoScan(raw)) {
      case BindAction(:final code):
        _submitBind(code);
      case UnrecognizedScan():
        _rejectUnrecognized(raw);
    }
  }

  void _rejectUnrecognized(String raw) {
    final now = DateTime.now();
    if (raw == _lastRejectedRaw &&
        _lastRejectedAt != null &&
        now.difference(_lastRejectedAt!) < const Duration(seconds: 3)) {
      return;
    }
    _lastRejectedRaw = raw;
    _lastRejectedAt = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('這不是 Eco-Sensing 的綁定 QR Code'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  Future<void> _submitBind(String code) async {
    setState(() {
      _busy = true;
      _submitting = true;
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final BindOutcome outcome;
    try {
      outcome = await ref.read(agentBindingApiProvider).bind(code);
    } on SessionExpiredException {
      // ApiClient 已觸發根層導回登入頁。
      if (mounted) Navigator.of(context).pop();
      return;
    } on AgentBindingApiException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      await _showResult(success: false, title: '綁定失敗', message: e.message);
      return;
    }
    if (!mounted) return;
    setState(() => _submitting = false);

    switch (outcome) {
      case BindOutcome.bound:
        ref.invalidate(deviceBindingsProvider);
        await _showResult(
          success: true,
          title: '已綁定這台電腦',
          message: '電腦端的綁定頁面會在數秒內自動顯示「已綁定」，之後 Eco-Agent 會在背景自動上傳。',
        );
      case BindOutcome.codeInvalid:
        await _showResult(
          success: false,
          title: '綁定碼已失效',
          message: '請在電腦上重新整理綁定頁後再掃一次。',
        );
    }
  }

  Future<void> _showResult({
    required bool success,
    required String title,
    required String message,
  }) async {
    final rescan = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          success ? Icons.check_circle_outline : Icons.error_outline,
          color: success ? AppColors.greenAccent : AppColors.red,
          size: 40,
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          if (!success)
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('關閉'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(!success),
            child: Text(success ? '完成' : '重新掃描'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (rescan == true) {
      setState(() => _busy = false);
    } else {
      Navigator.of(context).pop(success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        title: const Text('綁定電腦'),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              if (state.torchState == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: '手電筒',
                onPressed: _controller.toggleTorch,
                icon: Icon(
                  state.torchState == TorchState.on
                      ? Icons.flash_on
                      : Icons.flash_off,
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _CameraError(error: error),
          ),
          IgnorePointer(
            child: Column(
              children: [
                const Spacer(),
                const _ScanFrame(),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    '在電腦上開啟 Eco-Agent，從系統匣選「開始綁定」，\n將畫面上的 QR Code 對準框內',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          if (_submitting)
            Container(
              color: AppColors.black.withValues(alpha: 0.6),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: AppColors.white),
                  const SizedBox(height: 16),
                  Text(
                    '正在綁定這台電腦…',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 240,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
        border: Border.all(color: AppColors.greenAccent, width: 3),
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final message = switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied =>
        '未取得相機權限，請到系統設定允許 Eco-Sensing 使用相機。',
      MobileScannerErrorCode.unsupported => '此裝置不支援相機掃碼。',
      _ => '相機啟動失敗，請關閉後再試一次。',
    };
    return ColoredBox(
      color: AppColors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: AppColors.white,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
