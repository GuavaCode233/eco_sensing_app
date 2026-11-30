import 'package:flutter/material.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/features/gamification/presentation/employee/shared/widgets/demo_data_badge.dart';

/// Eco-Agent 上傳的一筆感測結果（context 文件 4.4「上傳 Payload」）。
///
/// 每筆為「某裝置某日某路徑」的扁平記錄；[fields] 依 `path_type` 而定，
/// 鍵名與 Agent payload 欄位一致。[co2eKg] 為後端查係數計算後的結果，
/// 不在 Agent payload 內。
class AgentUsageEntry {
  const AgentUsageEntry({
    required this.pathType,
    required this.eventId,
    required this.collectedAt,
    required this.fields,
    required this.co2eKg,
  });

  /// `computer`／`printer`／`drive`
  final String pathType;
  final String eventId;
  final String collectedAt;

  /// (payload 欄位名, 中文說明, 值)
  final List<(String, String, String)> fields;
  final double co2eKg;
}

/// 某員工某日的 Eco-Agent 數位能耗明細（三條感測路徑）。
class AgentUsageDetail {
  const AgentUsageDetail({
    required this.usageDate,
    required this.deviceName,
    required this.entries,
  });

  final String usageDate;
  final String deviceName;
  final List<AgentUsageEntry> entries;

  double get totalCo2eKg => entries.fold(0, (sum, entry) => sum + entry.co2eKg);
}

/// 範例資料：數值皆為示意。
const kSampleAgentUsageDetail = AgentUsageDetail(
  usageDate: '2026-11-29',
  deviceName: '辦公室筆電',
  entries: [
    AgentUsageEntry(
      pathType: 'computer',
      eventId: 'idt_8f3a…c21e:2026-11-29:computer',
      collectedAt: '2026-11-29T09:58:12.418Z',
      fields: [
        ('pc_active_hours', '活躍時數', '6.4 h'),
        ('pc_idle_hours', '閒置時數（開機未操作）', '1.6 h'),
        ('pc_avg_cpu_util', '平均 CPU 使用率', '18 %'),
        ('cpu_model', 'CPU 型號', 'Intel Core i5-1235U'),
      ],
      co2eKg: 0.02,
    ),
    AgentUsageEntry(
      pathType: 'printer',
      eventId: 'idt_8f3a…c21e:2026-11-29:printer',
      collectedAt: '2026-11-29T09:57:40.103Z',
      fields: [
        ('printer_serial', '印表機序號', 'VNB3K21457'),
        ('printer_page_counter', '頁數累計讀數（SNMP）', '18,436'),
      ],
      co2eKg: 0.11,
    ),
    AgentUsageEntry(
      pathType: 'drive',
      eventId: 'idt_8f3a…c21e:2026-11-29:drive',
      collectedAt: '2026-11-29T01:12:05.877Z',
      fields: [
        ('drive_usage_gb', '雲端儲存量（usageInDrive）', '12.4 GB'),
        ('drive_trash_gb', '垃圾桶佔用（可立即釋放）', '1.8 GB'),
      ],
      co2eKg: 0.003,
    ),
  ],
);

Future<void> showAgentUsageDetailSheet(
  BuildContext context,
  AgentUsageDetail detail,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.white,
    builder: (context) => _AgentUsageDetailSheet(detail: detail),
  );
}

class _AgentUsageDetailSheet extends StatelessWidget {
  const _AgentUsageDetailSheet({required this.detail});

  final AgentUsageDetail detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      builder: (context, scrollController) => ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(context).padding.bottom + 20,
        ),
        children: [
          Row(
            children: [
              Expanded(child: Text('數位能耗明細', style: textTheme.titleLarge)),
              const DemoDataBadge(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Eco-Agent・${detail.deviceName}・${detail.usageDate}',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '合計 ${detail.totalCo2eKg.toStringAsFixed(2)} kg CO₂e',
            style: textTheme.titleMedium?.copyWith(
              color: AppColors.starbucksGreen,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          for (final entry in detail.entries) ...[
            _EntrySection(entry: entry),
            const SizedBox(height: 12),
          ],
          Text(
            '上表為 Agent 上傳的原始感測量；碳排（co2e_kg）由後端依係數計算，不在 Agent payload 內。',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EntrySection extends StatelessWidget {
  const _EntrySection({required this.entry});

  final AgentUsageEntry entry;

  static const _titles = {
    'computer': ('電腦使用', Icons.laptop_mac_outlined),
    'printer': ('個人印表機', Icons.print_outlined),
    'drive': ('雲端儲存', Icons.cloud_outlined),
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (title, icon) =
        _titles[entry.pathType] ?? (entry.pathType, Icons.eco_outlined);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.neutralWarm,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.starbucksGreen),
              const SizedBox(width: 8),
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                entry.pathType,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontFamily: 'monospace',
                ),
              ),
              const Spacer(),
              Text(
                '${entry.co2eKg.toStringAsFixed(entry.co2eKg < 0.01 ? 3 : 2)} kg',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final (key, label, value) in entry.fields)
            _FieldRow(fieldKey: key, label: label, value: value),
          const Divider(height: 16, color: AppColors.ceramic),
          _FieldRow(
            fieldKey: 'collected_at',
            label: '採集時間（UTC）',
            value: entry.collectedAt,
          ),
          _FieldRow(fieldKey: 'event_id', label: '事件 ID', value: entry.eventId),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.fieldKey,
    required this.label,
    required this.value,
  });

  final String fieldKey;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.bodySmall),
                Text(
                  fieldKey,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontFamily: 'monospace',
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
