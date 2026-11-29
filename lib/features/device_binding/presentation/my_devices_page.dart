import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:eco_sensing_app/core/network/api_client.dart';
import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../data/agent_binding_api.dart';
import '../models/device_binding.dart';
import '../providers/device_binding_providers.dart';
import 'bind_computer_scan_page.dart';

/// 「我的裝置」：列出本人綁定的 Eco-Agent 電腦並遠端撤銷（§3.2、§3.3）。
class MyDevicesPage extends ConsumerWidget {
  const MyDevicesPage({super.key});

  Future<void> _openScanner(BuildContext context, WidgetRef ref) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const BindComputerScanPage()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bindings = ref.watch(deviceBindingsProvider);

    return Scaffold(
      backgroundColor: AppColors.neutralWarm,
      appBar: AppBar(title: const Text('我的裝置')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openScanner(context, ref),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('綁定電腦'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(deviceBindingsProvider.future),
        child: bindings.when(
          data: (items) => items.isEmpty
              ? const _EmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _BindingCard(binding: items[i]),
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _ErrorState(
            message: error is AgentBindingApiException
                ? error.message
                : '讀取裝置清單失敗，請稍後再試。',
            onRetry: () => ref.invalidate(deviceBindingsProvider),
          ),
        ),
      ),
    );
  }
}

class _BindingCard extends ConsumerStatefulWidget {
  const _BindingCard({required this.binding});

  final DeviceBinding binding;

  @override
  ConsumerState<_BindingCard> createState() => _BindingCardState();
}

class _BindingCardState extends ConsumerState<_BindingCard> {
  bool _revoking = false;

  static final _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  Future<void> _confirmRevoke() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('撤銷這台電腦？'),
        content: const Text(
          '撤銷後，這台電腦的 Eco-Agent 會在下次連線時停止上傳（最晚約 24 小時，'
          '且需電腦開機），並不是立即生效。之後若要繼續使用，需在電腦上重新綁定。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('撤銷'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _revoke();
  }

  Future<void> _revoke() async {
    setState(() => _revoking = true);
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      final outcome = await ref
          .read(agentBindingApiProvider)
          .revoke(widget.binding.id);
      message = switch (outcome) {
        RevokeOutcome.revoked => '已撤銷，該電腦下次連線時將停止上傳',
        RevokeOutcome.alreadyRevoked => '這台電腦先前已被撤銷',
        RevokeOutcome.notFound => '找不到這筆綁定，清單已重新整理',
      };
      ref.invalidate(deviceBindingsProvider);
    } on SessionExpiredException {
      return;
    } on AgentBindingApiException catch (e) {
      message = e.message;
    } finally {
      if (mounted) setState(() => _revoking = false);
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  String _relative(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return '剛剛';
    if (diff.inHours < 1) return '${diff.inMinutes} 分鐘前';
    if (diff.inDays < 1) return '${diff.inHours} 小時前';
    if (diff.inDays < 30) return '${diff.inDays} 天前';
    return _dateFormat.format(time);
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.binding;
    final textTheme = Theme.of(context).textTheme;
    final shortId = b.deviceId.length > 8
        ? b.deviceId.substring(0, 8)
        : b.deviceId;

    final details = <String>[
      '${_dateFormat.format(b.boundAt)} 綁定',
      if (b.isActive)
        b.lastSeen == null ? '尚未上線' : '最後上線 ${_relative(b.lastSeen!)}',
      if (!b.isActive && b.revokedAt != null)
        '${_dateFormat.format(b.revokedAt!)} 撤銷',
    ];

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          children: [
            Icon(
              Icons.computer_outlined,
              size: 32,
              color: b.isActive
                  ? AppColors.greenAccent
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '電腦 $shortId',
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusChip(active: b.isActive),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    details.join('・'),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (b.isActive)
              _revoking
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : TextButton(
                      onPressed: _confirmRevoke,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.red,
                      ),
                      child: const Text('撤銷'),
                    ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: active ? AppColors.greenLight : AppColors.ceramic,
        borderRadius: BorderRadius.circular(AppDecorations.pillRadius),
      ),
      child: Text(
        active ? '使用中' : '已撤銷',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: active ? AppColors.greenAccent : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    // ListView 讓 RefreshIndicator 在空清單時也能下拉。
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 80),
        Icon(
          Icons.computer_outlined,
          size: 56,
          color: AppColors.textSecondary.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 16),
        Text(
          '尚未綁定任何電腦',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '在電腦上開啟 Eco-Agent 顯示綁定 QR Code，再按下方「綁定電腦」掃描。',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 80),
        const Icon(Icons.cloud_off_outlined, size: 48, color: AppColors.red),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton(onPressed: onRetry, child: const Text('重試')),
        ),
      ],
    );
  }
}
