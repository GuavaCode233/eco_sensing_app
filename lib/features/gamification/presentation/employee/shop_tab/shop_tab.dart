import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import '../../../models/shop_item.dart';
import '../../../providers/creature_provider.dart';
import '../../../providers/shop_provider.dart';
import 'widgets/exchange_card.dart';
import 'widgets/shop_item_tile.dart';
import 'widgets/voucher_section.dart';

/// i減碳「商店」分頁：外觀道具、點數換碳幣、碳幣兌換禮券
class ShopTab extends ConsumerStatefulWidget {
  const ShopTab({super.key});

  @override
  ConsumerState<ShopTab> createState() => _ShopTabState();
}

class _ShopTabState extends ConsumerState<ShopTab> {
  ShopItemCategory _category = ShopItemCategory.creatureOutfit;

  @override
  Widget build(BuildContext context) {
    final items = ref
        .watch(shopProvider)
        .where((i) => i.category == _category)
        .toList();
    final activeCreature = ref.watch(creatureProvider.select((s) => s.active));
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      key: const PageStorageKey('i-reduce-shop-tab'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                  icon: Icons.checkroom_outlined,
                  title: '外觀道具',
                  subtitle: '用點數購買，買了就能裝備',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in ShopItemCategory.values)
                      ChoiceChip(
                        label: Text(c.label),
                        selected: c == _category,
                        onSelected: (_) => setState(() => _category = c),
                        selectedColor: AppColors.greenLight,
                        labelStyle: TextStyle(
                          color: c == _category
                              ? AppColors.starbucksGreen
                              : AppColors.textSecondary,
                          fontWeight: c == _category ? FontWeight.w700 : null,
                        ),
                        showCheckmark: false,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  switch (_category) {
                    ShopItemCategory.creatureOutfit =>
                      '服裝會穿在展示中的「${activeCreature.name}」身上',
                    ShopItemCategory.avatarFrame => '頭像框會套用到首頁與個人頁的頭像',
                    ShopItemCategory.profileCard => '卡片樣式會套用到個人頁上方的個人卡片',
                  },
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 172,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) => ShopItemTile(item: items[index]),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(
                  icon: Icons.currency_exchange,
                  title: '點數換碳幣',
                  subtitle: '固定匯率，每月有兌換上限',
                ),
                SizedBox(height: 8),
                ExchangeCard(),
              ],
            ),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle(
                  icon: Icons.card_giftcard_outlined,
                  title: '碳幣兌換禮券',
                  subtitle: '示意品項，尚未開放兌換',
                ),
                SizedBox(height: 8),
                VoucherSection(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.greenAccent),
        const SizedBox(width: 6),
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            subtitle,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
