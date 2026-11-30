import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import '../../../../providers/gamification_config_provider.dart';
import '../../../../providers/wallet_provider.dart';

/// 點數換碳幣：固定匯率、本月剩餘額度；超過上限時停用並說明原因（1.7 [D2]）
class ExchangeCard extends ConsumerStatefulWidget {
  const ExchangeCard({super.key});

  @override
  ConsumerState<ExchangeCard> createState() => _ExchangeCardState();
}

class _ExchangeCardState extends ConsumerState<ExchangeCard> {
  int _coins = 1;

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(gamificationConfigProvider);
    final wallet = ref.watch(walletProvider);
    final rate = config.pointsPerCarbonCoin;
    final cap = config.monthlyCarbonCoinCap;
    final remaining = ref
        .read(walletProvider.notifier)
        .remainingMonthlyExchange();
    final affordable = wallet.points ~/ rate;
    final maxCoins = math.min(remaining, affordable);
    final coins = maxCoins > 0 ? _coins.clamp(1, maxCoins) : 0;
    final capReached = remaining == 0;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _RateBadge(
                icon: Icons.stars_rounded,
                color: AppColors.gold,
              ),
              const SizedBox(width: 6),
              Text(
                '$rate 點',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward, size: 18),
              ),
              const _RateBadge(icon: Icons.eco, color: AppColors.greenAccent),
              const SizedBox(width: 6),
              Text(
                '1 碳幣',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '本月剩餘額度',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '$remaining / $cap 碳幣',
                style: textTheme.labelLarge?.copyWith(
                  color: capReached ? AppColors.red : AppColors.starbucksGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDecorations.pillRadius),
            child: LinearProgressIndicator(
              value: cap == 0 ? 0 : remaining / cap,
              minHeight: 8,
              backgroundColor: AppColors.ceramic,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.greenAccent,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showCapReason(context),
              icon: const Icon(Icons.help_outline, size: 16),
              label: const Text('為何設上限'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
            ),
          ),
          if (capReached)
            _Notice(
              color: AppColors.red,
              text:
                  '本月兌換額度已用完，下個月重置。'
                  '碳幣可以兌現，上限讓碳幣主要來自盤查參與。',
            )
          else if (affordable == 0)
            _Notice(
              color: AppColors.gold,
              text: '點數不足 $rate 點，完成任務或收取小生物產出來累積點數。',
            )
          else
            Row(
              children: [
                _StepButton(
                  icon: Icons.remove,
                  onPressed: coins > 1
                      ? () => setState(() => _coins = coins - 1)
                      : null,
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    '$coins',
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _StepButton(
                  icon: Icons.add,
                  onPressed: coins < maxCoins
                      ? () => setState(() => _coins = coins + 1)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _exchange(coins, coins * rate),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.greenAccent,
                    ),
                    child: Text('兌換（−${coins * rate} 點）'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _exchange(int coins, int cost) {
    final ok = ref.read(walletProvider.notifier).exchangeToCarbonCoins(coins);
    setState(() => _coins = 1);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(ok ? '已兌換 $coins 碳幣 −$cost 點' : '無法兌換：點數不足或超過本月上限'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showCapReason(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('為何設兌換上限'),
        content: const Text(
          '碳幣可以兌換現金或禮券，是企業的實際支出。'
          '點數的部分來源（小生物產出、分享等）與感測參與無關，'
          '若兌換沒有上限，不參與感測也能持續換到碳幣，'
          '會稀釋鼓勵歸戶的誘因，企業支出也無法預估。\n\n'
          '設上限讓碳幣主要來自盤查參與（1.7 [D2]）。'
          '匯率與上限為示意值，尚未校準。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('了解'),
          ),
        ],
      ),
    );
  }
}

class _RateBadge extends StatelessWidget {
  const _RateBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: AppDecorations.tintedSurface(color),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
