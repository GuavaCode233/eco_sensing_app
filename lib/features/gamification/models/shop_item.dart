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
