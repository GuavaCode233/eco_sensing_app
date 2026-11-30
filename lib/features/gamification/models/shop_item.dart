/// 商店道具類別
enum ShopItemCategory {
  creatureOutfit('小生物服裝'),
  avatarFrame('頭像框'),
  profileCard('個人卡片樣式');

  const ShopItemCategory(this.label);
  final String label;
}

class ShopItem {
  const ShopItem({
    required this.id,
    required this.category,
    required this.name,
    required this.emoji,
    required this.price,
    this.owned = false,
    this.equipped = false,
  });

  final String id;
  final ShopItemCategory category;
  final String name;
  final String emoji;

  /// 價格（點數）
  final int price;
  final bool owned;
  final bool equipped;

  ShopItem copyWith({bool? owned, bool? equipped}) {
    return ShopItem(
      id: id,
      category: category,
      name: name,
      emoji: emoji,
      price: price,
      owned: owned ?? this.owned,
      equipped: equipped ?? this.equipped,
    );
  }
}

/// 小生物服裝目錄（示意品項；P4 商店沿用並擴充）
const kCreatureOutfits = [
  ShopItem(
    id: 'outfit_top_hat',
    category: ShopItemCategory.creatureOutfit,
    name: '紳士帽',
    emoji: '🎩',
    price: 300,
  ),
  ShopItem(
    id: 'outfit_scarf',
    category: ShopItemCategory.creatureOutfit,
    name: '暖暖圍巾',
    emoji: '🧣',
    price: 200,
  ),
];

/// 服裝 id 對應的 emoji；未裝備或查無品項時回傳 null
String? creatureOutfitEmoji(String? outfitItemId) {
  if (outfitItemId == null) return null;
  for (final item in kCreatureOutfits) {
    if (item.id == outfitItemId) return item.emoji;
  }
  return null;
}
