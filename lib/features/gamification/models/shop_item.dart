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
    this.colors = const [],
    this.owned = false,
    this.equipped = false,
  });

  final String id;
  final ShopItemCategory category;
  final String name;
  final String emoji;

  /// 價格（點數）
  final int price;

  /// 頭像框與卡片樣式的漸層色（ARGB），服裝不使用
  final List<int> colors;
  final bool owned;

  /// 頭像框與卡片樣式是否裝備中；服裝的裝備狀態記在 Creature.outfitItemId
  final bool equipped;

  ShopItem copyWith({bool? owned, bool? equipped}) {
    return ShopItem(
      id: id,
      category: category,
      name: name,
      emoji: emoji,
      price: price,
      colors: colors,
      owned: owned ?? this.owned,
      equipped: equipped ?? this.equipped,
    );
  }
}

/// 商店目錄（示意品項與價格）
const kShopCatalog = [
  // 小生物服裝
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
  ShopItem(
    id: 'outfit_bow',
    category: ShopItemCategory.creatureOutfit,
    name: '蝴蝶結',
    emoji: '🎀',
    price: 150,
  ),
  ShopItem(
    id: 'outfit_crown',
    category: ShopItemCategory.creatureOutfit,
    name: '小皇冠',
    emoji: '👑',
    price: 600,
  ),
  // 頭像框
  ShopItem(
    id: 'frame_leaf',
    category: ShopItemCategory.avatarFrame,
    name: '葉片框',
    emoji: '🌿',
    price: 250,
    colors: [0xFF00754A, 0xFF9BD3AE],
  ),
  ShopItem(
    id: 'frame_ocean',
    category: ShopItemCategory.avatarFrame,
    name: '海洋框',
    emoji: '🌊',
    price: 350,
    colors: [0xFF2F6FB0, 0xFF7FD1E8],
  ),
  ShopItem(
    id: 'frame_gold',
    category: ShopItemCategory.avatarFrame,
    name: '金色框',
    emoji: '✨',
    price: 500,
    colors: [0xFFCBA258, 0xFFF3DC8C],
  ),
  // 個人卡片樣式（套用在個人頁上方卡片）
  ShopItem(
    id: 'card_forest',
    category: ShopItemCategory.profileCard,
    name: '森林',
    emoji: '🌲',
    price: 300,
    colors: [0xFF1E3932, 0xFF2E7D57],
  ),
  ShopItem(
    id: 'card_sunset',
    category: ShopItemCategory.profileCard,
    name: '夕陽',
    emoji: '🌅',
    price: 300,
    colors: [0xFFB5532B, 0xFFE0A050],
  ),
  ShopItem(
    id: 'card_galaxy',
    category: ShopItemCategory.profileCard,
    name: '星空',
    emoji: '🌌',
    price: 450,
    colors: [0xFF2A2350, 0xFF6A4FB0],
  ),
];

/// 服裝 id 對應的 emoji；未裝備或查無品項時回傳 null
String? creatureOutfitEmoji(String? outfitItemId) {
  if (outfitItemId == null) return null;
  for (final item in kShopCatalog) {
    if (item.id == outfitItemId) return item.emoji;
  }
  return null;
}

/// 碳幣兌換禮券（示意品項，尚未開放）
class VoucherItem {
  const VoucherItem({
    required this.name,
    required this.emoji,
    required this.carbonCoins,
  });

  final String name;
  final String emoji;
  final int carbonCoins;
}

const kVoucherCatalog = [
  VoucherItem(name: '超商禮券 100 元', emoji: '🏪', carbonCoins: 500),
  VoucherItem(name: '咖啡兌換券', emoji: '☕', carbonCoins: 300),
  VoucherItem(name: '環保餐具組', emoji: '🥢', carbonCoins: 800),
];
