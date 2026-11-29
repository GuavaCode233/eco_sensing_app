import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/features/gamification/providers/wallet_provider.dart';
import '../../../../user/models/user_profile.dart';
import '../../../../user/providers/current_user_provider.dart';

class DashboardHeader extends ConsumerWidget {
  // 員工儀表板頂部背景與資訊
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(currentUserProvider); // 從 provider 獲取用戶資料
    final level = ref.watch(userLevelProvider).level;
    final carbonCoins = ref.watch(walletProvider.select((w) => w.carbonCoins));

    return Column(
      children: [
        // 頂部漸變背景
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 用戶信息區塊
              _buildUserInfoCard(
                context,
                userProfile: userProfile,
                level: level,
                carbonCoins: carbonCoins,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 用戶信息卡片
  Widget _buildUserInfoCard(
    BuildContext context, {
    required UserProfile userProfile,
    required int level,
    required int carbonCoins,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 用戶名、等級和碳幣信息
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    child: Icon(
                      Icons.person,
                      size: 28,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '歡迎,',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        userProfile.displayName, // 從 userProfile 獲取用戶名
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    child: _buildInfoTile(
                      icon: Icons.star,
                      label: 'Lv.',
                      value: level.toString(),
                      backgroundColor: Colors.amber,
                      context: context,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    child: _buildInfoTile(
                      icon: Icons.eco_outlined,
                      label: '碳幣',
                      value: carbonCoins.toString(),
                      backgroundColor: Colors.green,
                      context: context,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 信息磚塊
  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    required Color backgroundColor,
    required BuildContext context,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: backgroundColor.withValues(alpha: 0.7)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: backgroundColor, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: backgroundColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
