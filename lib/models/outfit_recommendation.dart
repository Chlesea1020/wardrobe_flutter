import 'clothing_item.dart';
import 'enums.dart';

class OutfitRecommendation {
  final String id;
  final List<ClothingItem> items;
  final String colorLogic;
  final String styleMatch;
  final double overallScore;
  final List<OutingScene> sceneTags;

  OutfitRecommendation({
    required this.items,
    required this.colorLogic,
    required this.styleMatch,
    required this.overallScore,
    required this.sceneTags,
    String? id,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  ClothingItem? itemForCategory(ClothingCategory category) {
    for (final item in items) {
      if (item.category == category) return item;
    }
    return null;
  }

  ClothingItem? get top => itemForCategory(ClothingCategory.top);
  ClothingItem? get bottom => itemForCategory(ClothingCategory.bottom);
  ClothingItem? get outerwear => itemForCategory(ClothingCategory.outerwear);
  ClothingItem? get shoes => itemForCategory(ClothingCategory.shoes);
  ClothingItem? get accessory => itemForCategory(ClothingCategory.accessory);
  ClothingItem? get dress => itemForCategory(ClothingCategory.dress);
}

/// 筛选条件
class OutfitFilterCriteria {
  Set<ColorTheme> colors = {};
  Set<ClothingStyle> styles = {};
  Set<Season> seasons = {};
  Set<OutingScene> scenes = {};
  Set<ClothingCategory> categories = {};
  String searchText = '';

  bool get isEmpty =>
      colors.isEmpty &&
      styles.isEmpty &&
      seasons.isEmpty &&
      scenes.isEmpty &&
      categories.isEmpty &&
      searchText.isEmpty;

  OutfitFilterCriteria copy() {
    final c = OutfitFilterCriteria();
    c.colors = Set.from(colors);
    c.styles = Set.from(styles);
    c.seasons = Set.from(seasons);
    c.scenes = Set.from(scenes);
    c.categories = Set.from(categories);
    c.searchText = searchText;
    return c;
  }
}
