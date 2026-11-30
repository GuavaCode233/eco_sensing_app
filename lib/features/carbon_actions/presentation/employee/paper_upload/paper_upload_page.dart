import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import 'package:eco_sensing_app/features/carbon_actions/models/action_task.dart';
import 'package:eco_sensing_app/features/carbon_actions/providers/action_tasks_provider.dart';

/// 手動上傳用紙量（假資料：送出後只在本地記錄並發放回饋，不呼叫後端）
class PaperUploadPage extends ConsumerStatefulWidget {
  const PaperUploadPage({super.key, required this.task});

  final ActionTask task;

  @override
  ConsumerState<PaperUploadPage> createState() => _PaperUploadPageState();
}

class _PaperUploadPageState extends ConsumerState<PaperUploadPage> {
  final _sheetsController = TextEditingController(text: '120');
  bool _doubleSided = true;

  int? get _sheets => int.tryParse(_sheetsController.text);

  @override
  void dispose() {
    _sheetsController.dispose();
    super.dispose();
  }

  void _submit() {
    final sheets = _sheets;
    if (sheets == null || sheets <= 0) return;
    final task = widget.task;
    ref.read(completedActionTasksProvider.notifier).completeTask(task);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已上傳 $sheets 張用紙量：+${task.exp} EXP、+${task.points} 點'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.neutralWarm,
      appBar: AppBar(title: const Text('手動上傳用紙量')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('回報期間', style: textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(
                  '${now.year} 年 ${now.month} 月',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.starbucksGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _sheetsController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: '列印用紙張數',
                    suffixText: '張',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('多數為雙面列印'),
                  value: _doubleSided,
                  onChanged: (v) => setState(() => _doubleSided = v),
                ),
                const SizedBox(height: 4),
                Text(
                  '補足印表機無法自動感測的部分。回饋只看有沒有上傳，不看用紙多寡。',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: (_sheets ?? 0) > 0 ? _submit : null,
            icon: const Icon(Icons.upload_outlined),
            label: Text('送出（+${widget.task.exp} EXP、+${widget.task.points} 點）'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.starbucksGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
