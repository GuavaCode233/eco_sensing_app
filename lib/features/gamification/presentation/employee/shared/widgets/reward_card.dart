import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../../../../providers/gamification_config_provider.dart';
import '../../../../providers/monthly_participation_provider.dart';
import '../../../../providers/wallet_provider.dart';
import 'demo_data_badge.dart';

/// 本月結算：顯示各模組參與量與依參與量發放的碳幣，不比較減碳量（2.1 [D2]）
class RewardCard extends ConsumerWidget {
  const RewardCard({super.key});

  static void show(BuildContext context) {
    showDialog(context: context, builder: (context) => const RewardCard());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(monthlyParticipationProvider);
    final config = ref.watch(gamificationConfigProvider);
    final projectedCoins = ref.watch(projectedMonthlyCarbonCoinsProvider);
    final now = DateTime.now();
    final pointsEarned = ref.watch(
      walletProvider.select((w) => w.pointsEarnedInMonth(now)),
    );
    final score = config.participationScore(
      attributions: p.attributions,
      ecoAgentOnlineDays: p.ecoAgentOnlineDays,
      manualUploads: p.manualUploads,
    );
    final textTheme = Theme.of(context).textTheme;

    final modules = [
      _ModuleRow(
        icon: Icons.delete_outline,
        name: '廢棄物歸戶',
        amount: '${p.wasteAttributions} 筆',
        score: p.wasteAttributions * config.weightAttribution,
      ),
      _ModuleRow(
        icon: Icons.flight_takeoff,
        name: '差旅登錄',
        amount: '${p.travelAttributions} 筆',
        score: p.travelAttributions * config.weightAttribution,
      ),
      _ModuleRow(
        icon: Icons.description_outlined,
        name: '用紙量上傳',
        amount: '${p.manualUploads} 次',
        score: p.manualUploads * config.weightManualUpload,
      ),
      _ModuleRow(
        icon: Icons.computer_outlined,
        name: 'Eco-Agent 在線',
        amount: '${p.ecoAgentOnlineDays} 天',
        score: p.ecoAgentOnlineDays * config.weightEcoAgentOnlineDay,
      ),
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Container(
          decoration: AppDecorations.card(),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${now.year}年${now.month}月 參與結算',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: DemoDataBadge(),
              ),
              const SizedBox(height: 12),
              _ScoreSummary(score: score, participation: p),
              const SizedBox(height: 20),
              Text(
                '各模組參與明細',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < modules.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                modules[i],
              ],
              const SizedBox(height: 20),
              _RewardsBand(
                projectedCoins: projectedCoins,
                pointsEarned: pointsEarned,
              ),
              const SizedBox(height: 8),
              Text(
                '碳幣於月底依綜合參與分發放（每 ${config.participationScorePerCarbonCoin} 分 '
                '1 碳幣，示意），不依減碳量計算。',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.starbucksGreen,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('確認'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreSummary extends StatelessWidget {
  const _ScoreSummary({required this.score, required this.participation});

  final int score;
  final MonthlyParticipation participation;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rate = (participation.participationRate * 100).round();

    return Container(
      decoration: AppDecorations.tintedSurface(AppColors.greenAccent),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '綜合參與分',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '$score',
                  style: textTheme.headlineMedium?.copyWith(
                    color: AppColors.starbucksGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '參與率',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '$rate%',
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.greenAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${participation.activeDays} / ${participation.workdays} 工作日',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.icon,
    required this.name,
    required this.amount,
    required this.score,
  });

  final IconData icon;
  final String name;
  final String amount;
  final int score;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.greenLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.starbucksGreen, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            name,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        Text(
          amount,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.starbucksGreen.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '+$score 分',
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.starbucksGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _RewardsBand extends StatelessWidget {
  const _RewardsBand({
    required this.projectedCoins,
    required this.pointsEarned,
  });

  final int projectedCoins;
  final int pointsEarned;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.rewardsBand(),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: _RewardItem(
              icon: Icons.eco,
              label: '依參與量發放碳幣（預計）',
              value: '+$projectedCoins',
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppColors.white.withValues(alpha: 0.3),
          ),
          Expanded(
            child: _RewardItem(
              icon: Icons.stars_rounded,
              label: '本月獲得點數',
              value: '+$pointsEarned',
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardItem extends StatelessWidget {
  const _RewardItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(icon, color: AppColors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: textTheme.labelSmall?.copyWith(color: AppColors.white),
        ),
      ],
    );
  }
}
