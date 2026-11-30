import 'package:flutter/material.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/widgets/app_card.dart';
import '../../../../models/shop_item.dart';

/// 碳幣兌換禮券：示意品項，按鈕停用並標示「示意，尚未開放」
class VoucherSection extends StatelessWidget {
  const VoucherSection({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < kVoucherCatalog.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: Text(
                kVoucherCatalog[i].emoji,
                style: const TextStyle(fontSize: 28),
              ),
              title: Text(
                kVoucherCatalog[i].name,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Row(
                children: [
                  const Icon(Icons.eco, size: 14, color: AppColors.greenAccent),
                  const SizedBox(width: 4),
                  Text('${kVoucherCatalog[i].carbonCoins} 碳幣'),
                ],
              ),
              trailing: const OutlinedButton(
                onPressed: null,
                style: ButtonStyle(visualDensity: VisualDensity.compact),
                child: Text('示意，尚未開放'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
