class PresetItem {
  final String name;
  final int cycleDays;
  final int? defaultPriceYen;
  final String iconKey;
  final String description;

  const PresetItem({
    required this.name,
    required this.cycleDays,
    this.defaultPriceYen,
    required this.iconKey,
    required this.description,
  });
}

const List<PresetItem> presetItems = [
  PresetItem(name: '歯ブラシ', cycleDays: 30, defaultPriceYen: 200, iconKey: 'toothbrush', description: '1ヶ月で毛先が広がります'),
  PresetItem(name: 'コンタクトレンズ(2週間)', cycleDays: 14, defaultPriceYen: 1500, iconKey: 'contact', description: '2週間交換タイプ'),
  PresetItem(name: 'コンタクトレンズ(1ヶ月)', cycleDays: 30, defaultPriceYen: 2000, iconKey: 'contact', description: '1ヶ月交換タイプ'),
  PresetItem(name: 'エアコンフィルター掃除', cycleDays: 14, iconKey: 'aircon', description: '2週間ごとの掃除推奨'),
  PresetItem(name: '浄水カートリッジ', cycleDays: 90, defaultPriceYen: 3000, iconKey: 'water', description: '一般的に3ヶ月'),
  PresetItem(name: 'シャンプー', cycleDays: 60, defaultPriceYen: 800, iconKey: 'shampoo', description: '使用量で調整'),
  PresetItem(name: '台所スポンジ', cycleDays: 14, defaultPriceYen: 100, iconKey: 'sponge', description: '雑菌増殖を防ぐ'),
  PresetItem(name: 'まな板の漂白', cycleDays: 7, iconKey: 'cutting_board', description: '週1回'),
  PresetItem(name: 'ふきん', cycleDays: 30, defaultPriceYen: 300, iconKey: 'cloth', description: '黄ばみが目立つ前に'),
  PresetItem(name: '化粧水', cycleDays: 90, defaultPriceYen: 2000, iconKey: 'cosmetic', description: '開封後3ヶ月目安'),
  PresetItem(name: 'マスカラ', cycleDays: 90, defaultPriceYen: 1500, iconKey: 'cosmetic', description: '雑菌対策で3ヶ月'),
  PresetItem(name: '加湿器のフィルター/水', cycleDays: 7, iconKey: 'humidifier', description: '週1で水交換'),
  PresetItem(name: '空気清浄機フィルター', cycleDays: 180, defaultPriceYen: 4000, iconKey: 'air_purifier', description: '半年目安'),
  PresetItem(name: 'サプリメント', cycleDays: 30, defaultPriceYen: 2000, iconKey: 'supplement', description: '1ヶ月分の購入サイクル'),
  PresetItem(name: '枕', cycleDays: 730, defaultPriceYen: 5000, iconKey: 'pillow', description: '2年目安'),
  PresetItem(name: '靴のインソール', cycleDays: 180, defaultPriceYen: 1500, iconKey: 'shoes', description: '半年〜1年'),
  PresetItem(name: '車のワイパー', cycleDays: 365, defaultPriceYen: 3000, iconKey: 'car', description: '年1回'),
  PresetItem(name: '洗濯機の糸くずフィルター', cycleDays: 7, iconKey: 'laundry', description: '週1掃除'),
  PresetItem(name: '電動歯ブラシの替えブラシ', cycleDays: 90, defaultPriceYen: 1000, iconKey: 'toothbrush', description: '3ヶ月目安'),
  PresetItem(name: '冷蔵庫の脱臭剤', cycleDays: 90, defaultPriceYen: 500, iconKey: 'fridge', description: '3ヶ月で効果低下'),
];

// オンボーディングでデフォルトチェックされるインデックス
const defaultSelectedIndices = {0, 1, 3, 6, 11};
