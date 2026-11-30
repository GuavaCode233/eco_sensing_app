import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/points_transaction.dart';
import '../models/shop_item.dart';
import 'creature_provider.dart';
import 'wallet_provider.dart';

/// 購買結果
enum PurchaseResult { success, alreadyOwned, insufficientPoints, notFound }

/// 商店道具與持有狀態（模擬資料，存在記憶體，重開 App 會重置）
class ShopNotifier extends Notifier<List<ShopItem>> {
  @override
  List<ShopItem> build() => [
    // 小芽預設戴著紳士帽，故視為已購買
    for (final item in kShopCatalog)
      item.id == 'outfit_top_hat' ? item.copyWith(owned: true) : item,
  ];

  ShopItem? byId(String id) {
    for (final item in state) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// 用點數購買；購買後頭像框與卡片樣式自動裝備，服裝裝到展示中的小生物
  PurchaseResult buy(String id) {
    final item = byId(id);
    if (item == null) return PurchaseResult.notFound;
    if (item.owned) return PurchaseResult.alreadyOwned;
    final ok = ref
        .read(walletProvider.notifier)
        .spend(
          points: item.price,
          source: PointsSource.shop,
          description: '購買${item.category.label}「${item.name}」',
        );
    if (!ok) return PurchaseResult.insufficientPoints;
    _replace(item.copyWith(owned: true));
    equip(id);
    return PurchaseResult.success;
  }

  /// 裝備已持有的道具；同類別一次只能裝備一件
  void equip(String id) {
    final item = byId(id);
    if (item == null || !item.owned) return;
    if (item.category == ShopItemCategory.creatureOutfit) {
      final creatures = ref.read(creatureProvider.notifier);
      creatures.setOutfit(ref.read(creatureProvider).activeId, id);
      return;
    }
    state = [
      for (final i in state)
        i.category == item.category ? i.copyWith(equipped: i.id == id) : i,
    ];
  }

  /// 卸下道具（服裝從展示中的小生物卸下）
  void unequip(String id) {
    final item = byId(id);
    if (item == null) return;
    if (item.category == ShopItemCategory.creatureOutfit) {
      final creatures = ref.read(creatureProvider);
      if (creatures.active.outfitItemId == id) {
        ref.read(creatureProvider.notifier).setOutfit(creatures.activeId, null);
      }
      return;
    }
    _replace(item.copyWith(equipped: false));
  }

  void _replace(ShopItem updated) {
    state = [for (final i in state) i.id == updated.id ? updated : i];
  }
}

final shopProvider = NotifierProvider<ShopNotifier, List<ShopItem>>(
  ShopNotifier.new,
);

/// 裝備中的頭像框（首頁與個人頁的頭像使用）
final equippedAvatarFrameProvider = Provider<ShopItem?>(
  (ref) => _equipped(ref.watch(shopProvider), ShopItemCategory.avatarFrame),
);

/// 裝備中的個人卡片樣式（個人頁上方卡片使用）
final equippedProfileCardProvider = Provider<ShopItem?>(
  (ref) => _equipped(ref.watch(shopProvider), ShopItemCategory.profileCard),
);

ShopItem? _equipped(List<ShopItem> items, ShopItemCategory category) {
  for (final item in items) {
    if (item.category == category && item.equipped) return item;
  }
  return null;
}
