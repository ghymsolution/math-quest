/// أصناف المتجر المحلية. النقاط هي دنانير اللعبة المحفوظة في ملف التلميذ.
class ShopItem {
  const ShopItem({
    required this.id,
    required this.title,
    required this.cost,
    required this.emoji,
  });

  final String id;
  final String title;
  final int cost;
  final String emoji;
}

const shopItems = <ShopItem>[
  ShopItem(id: 'hat', title: 'قبعة المستكشف', cost: 30, emoji: '🎩'),
  ShopItem(id: 'compass', title: 'بوصلة الكنز', cost: 60, emoji: '🧭'),
  ShopItem(id: 'badge', title: 'وسام البطل', cost: 100, emoji: '🏅'),
  ShopItem(id: 'boat', title: 'قارب الفانوس', cost: 150, emoji: '⛵'),
];
