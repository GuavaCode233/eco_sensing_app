import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:eco_sensing_app/core/theme/app_colors.dart';
import 'package:eco_sensing_app/core/theme/app_decorations.dart';
import '../../../../models/shop_item.dart';
import '../../../../providers/creature_provider.dart';
import '../../../../providers/shop_provider.dart';
import '../../../../providers/wallet_provider.dart';
import '../../shared/widgets/framed_avatar.dart';

/// 外觀道具卡：預覽、名稱，以及購買／裝備／已裝備按鈕
class ShopItemTile extends ConsumerWidget {
  const ShopItemTile({super.key, required this.item});

  final ShopItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(walletProvider.select((w) => w.points));
    final activeCreature = ref.watch(creatureProvider.select((s) => s.active));
    final equipped = item.category == ShopItemCategory.creatureOutfit
        ? activeCreature.outfitItemId == item.id
        : item.equipped;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
        border: Border.all(
          color: equipped ? AppColors.greenAccent : AppColors.ceramic,
          width: equipped ? 2 : 1,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
      child: Column(
        children: [
          SizedBox(
            height: 64,
            child: Center(
              child: _Preview(
                item: item,
                creatureEmoji: activeCreature.stageEmoji,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.name,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: _ActionButton(
              item: item,
              equipped: equipped,
              affordable: points >= item.price,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends ConsumerWidget {
  const _ActionButton({
    required this.item,
    required this.equipped,
    required this.affordable,
  });

  final ShopItem item;
  final bool equipped;
  final bool affordable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.read(shopProvider.notifier);
    const density = VisualDensity.compact;
    const padding = EdgeInsets.symmetric(horizontal: 4);

    if (!item.owned) {
      return FilledButton.icon(
        onPressed: affordable ? () => _confirmBuy(context, ref) : null,
        icon: const Icon(Icons.stars_rounded, size: 16),
        label: Text('${item.price}'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.gold,
          visualDensity: density,
          padding: padding,
        ),
      );
    }
    if (equipped) {
      return FilledButton.tonal(
        onPressed: () => shop.unequip(item.id),
        style: FilledButton.styleFrom(
          foregroundColor: AppColors.starbucksGreen,
          backgroundColor: AppColors.greenLight,
          visualDensity: density,
          padding: padding,
        ),
        child: const Text('已裝備'),
      );
    }
    return OutlinedButton(
      onPressed: () => shop.equip(item.id),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.starbucksGreen,
        visualDensity: density,
        padding: padding,
      ),
      child: const Text('裝備'),
    );
  }

  Future<void> _confirmBuy(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('購買「${item.name}」'),
        content: Text('花費 ${item.price} 點購買${item.category.label}，購買後會自動裝備。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('購買'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = ref.read(shopProvider.notifier).buy(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result == PurchaseResult.success
                ? '已購買並裝備「${item.name}」 −${item.price} 點'
                : '點數不足，無法購買',
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

/// 依類別預覽道具效果
class _Preview extends StatelessWidget {
  const _Preview({required this.item, required this.creatureEmoji});

  final ShopItem item;
  final String creatureEmoji;

  @override
  Widget build(BuildContext context) {
    switch (item.category) {
      case ShopItemCategory.creatureOutfit:
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Text(creatureEmoji, style: const TextStyle(fontSize: 36)),
            Positioned(
              top: -6,
              child: Text(item.emoji, style: const TextStyle(fontSize: 20)),
            ),
          ],
        );
      case ShopItemCategory.avatarFrame:
        return AvatarFrameRing(
          frame: item,
          child: Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.greenLight,
            ),
            child: const Icon(
              Icons.person_outline,
              color: AppColors.starbucksGreen,
            ),
          ),
        );
      case ShopItemCategory.profileCard:
        return Container(
          width: 84,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [for (final c in item.colors) Color(c)],
            ),
          ),
          alignment: Alignment.center,
          child: Text(item.emoji, style: const TextStyle(fontSize: 22)),
        );
    }
  }
}
