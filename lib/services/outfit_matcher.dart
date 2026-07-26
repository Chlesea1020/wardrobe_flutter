import '../models/clothing_item.dart';
import '../models/outfit_recommendation.dart';
import '../models/weather_info.dart';
import '../models/enums.dart';

/// 智能搭配引擎
class OutfitMatcher {
  // ============================================================
  //  Single Item Based Matching
  // ============================================================

  /// 选中一件衣服，生成 3~4 套完整搭配
  static List<OutfitRecommendation> generateOutfits(
    ClothingItem selectedItem,
    List<ClothingItem> allItems,
  ) {
    // 确定需要搭配的类别
    final neededCategories = _neededCategoriesFor(selectedItem);

    // 为每个需要的类别收集候选单品并评分
    final categoryCandidates =
        <ClothingCategory, List<({ClothingItem item, double score})>>{};

    for (final category in neededCategories) {
      final candidates = allItems
          .where((e) => e.category == category && e.id != selectedItem.id)
          .toList();
      final scored = candidates
          .map((item) => ({'item': item, 'score': compatibilityScore(selectedItem, item)}))
          .toList()
        ..sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));

      // 取前 6 个候选
      final topScored = scored.take(6).map((e) {
        return (item: e['item'] as ClothingItem, score: e['score'] as double);
      }).toList();

      categoryCandidates[category] = topScored;
    }

    // 生成搭配组合
    final outfits = <OutfitRecommendation>[];
    const maxOutfits = 4;

    // 策略 1: 全部取最高分
    final outfit0 = _buildOutfit(selectedItem, categoryCandidates, 0);
    if (outfit0 != null) outfits.add(outfit0);

    // 策略 2~4: 在不同类别中取第 2/3 名候选以产生多样化
    for (var variant = 1; variant < maxOutfits; variant++) {
      final outfit = _buildOutfit(selectedItem, categoryCandidates, variant);
      if (outfit != null) {
        final isDuplicate = outfits.any((existing) {
          final existingIds = existing.items.map((e) => e.id).toSet();
          final newIds = outfit.items.map((e) => e.id).toSet();
          return existingIds.length == newIds.length &&
              existingIds.containsAll(newIds);
        });
        if (!isDuplicate) outfits.add(outfit);
      }
    }

    // 如果不够 3 套，尝试更多变体
    var extraVariant = maxOutfits;
    while (outfits.length < 3 && extraVariant < 10) {
      final outfit = _buildOutfit(selectedItem, categoryCandidates, extraVariant);
      if (outfit != null) {
        final isDuplicate = outfits.any((existing) {
          final existingIds = existing.items.map((e) => e.id).toSet();
          final newIds = outfit.items.map((e) => e.id).toSet();
          return existingIds.length == newIds.length &&
              existingIds.containsAll(newIds);
        });
        if (!isDuplicate) outfits.add(outfit);
      }
      extraVariant++;
    }

    return outfits.take(4).toList();
  }

  /// 根据选中单品的类别，确定搭配还需要的类别
  static List<ClothingCategory> _neededCategoriesFor(ClothingItem item) {
    switch (item.category) {
      case ClothingCategory.top:
        return [ClothingCategory.bottom, ClothingCategory.outerwear, ClothingCategory.shoes, ClothingCategory.accessory];
      case ClothingCategory.bottom:
        return [ClothingCategory.top, ClothingCategory.outerwear, ClothingCategory.shoes, ClothingCategory.accessory];
      case ClothingCategory.outerwear:
        return [ClothingCategory.top, ClothingCategory.bottom, ClothingCategory.shoes, ClothingCategory.accessory];
      case ClothingCategory.shoes:
        return [ClothingCategory.top, ClothingCategory.bottom, ClothingCategory.outerwear, ClothingCategory.accessory];
      case ClothingCategory.accessory:
        return [ClothingCategory.top, ClothingCategory.bottom, ClothingCategory.outerwear, ClothingCategory.shoes];
      case ClothingCategory.dress:
        return [ClothingCategory.outerwear, ClothingCategory.shoes, ClothingCategory.accessory];
    }
  }

  /// 构建一套搭配
  static OutfitRecommendation? _buildOutfit(
    ClothingItem selectedItem,
    Map<ClothingCategory, List<({ClothingItem item, double score})>> candidates,
    int variantIndex,
  ) {
    final outfitItems = <ClothingItem>[selectedItem];
    var totalScore = 0.0;
    final colorPairs = <(ColorTheme, ColorTheme)>[];

    for (final entry in candidates.entries) {
      final scored = entry.value;
      if (scored.isEmpty) continue;
      // 按变体索引取候选
      final idx = variantIndex < scored.length ? variantIndex : scored.length - 1;
      final picked = scored[idx];
      outfitItems.add(picked.item);
      totalScore += picked.score;
      colorPairs.add((selectedItem.color, picked.item.color));
    }

    if (outfitItems.length < 2) return null;

    final avgScore = totalScore / (outfitItems.length - 1);

    // 收集所有风格和场景
    final styles = outfitItems.map((e) => e.style).toSet();
    final allScenes = <OutingScene>[];
    for (final item in outfitItems) {
      allScenes.addAll(item.scenes);
    }
    final commonScenes = allScenes.where((scene) {
      return outfitItems.every((e) => e.scenes.contains(scene) || e.scenes.isEmpty);
    }).toList();
    final sceneTags = commonScenes.toSet().toList();

    final colorLogic = _describeColorLogic(colorPairs, selectedItem.color);
    final styleMatch = _describeStyleMatch(styles);

    return OutfitRecommendation(
      items: outfitItems,
      colorLogic: colorLogic,
      styleMatch: styleMatch,
      overallScore: avgScore,
      sceneTags: sceneTags,
    );
  }

  // ============================================================
  //  Compatibility Scoring
  // ============================================================

  /// 两件单品的兼容性评分 (0~1)
  static double compatibilityScore(ClothingItem a, ClothingItem b) {
    final colorScore = colorCompatibility(a.color, b.color);
    final styleScore = styleCompatibility(a.style, b.style);
    final seasonScore = seasonCompatibility(a.seasons, b.seasons);
    final sceneScore = sceneCompatibility(a.scenes, b.scenes);
    final frequencyBonus = (a.frequency.score + b.frequency.score) / 2 * 0.1;

    final total = colorScore * 0.4 +
        styleScore * 0.3 +
        seasonScore * 0.15 +
        sceneScore * 0.15 +
        frequencyBonus;
    return total > 1.0 ? 1.0 : total;
  }

  /// 色彩兼容性评分
  static double colorCompatibility(ColorTheme a, ColorTheme b) {
    // 花色与任何色百搭
    if (a == ColorTheme.multicolor || b == ColorTheme.multicolor) return 0.85;
    // 同色 = 单色搭配
    if (a == b) return 0.75;

    final groupA = a.group;
    final groupB = b.group;

    // 中性色 + 任何色 = 安全百搭
    if (groupA == ColorGroup.neutral || groupB == ColorGroup.neutral) return 0.90;

    // 同色系 = 邻近色搭配
    if (groupA == groupB) return 0.80;

    // 暖 + 冷 = 互补色搭配
    if ((groupA == ColorGroup.warm && groupB == ColorGroup.cool) ||
        (groupA == ColorGroup.cool && groupB == ColorGroup.warm)) {
      final diff = (a.hueAngle - b.hueAngle).abs();
      final normalizedDiff = diff < 360 - diff ? diff : 360 - diff;
      if (normalizedDiff > 150) return 0.65; // 强对比互补色
      return 0.55; // 一般对比
    }

    return 0.50;
  }

  /// 风格兼容性评分
  static double styleCompatibility(ClothingStyle a, ClothingStyle b) {
    if (a == b) return 1.0;

    final compatiblePairs = <Set<ClothingStyle>>{
      {ClothingStyle.casual, ClothingStyle.sporty},
      {ClothingStyle.casual, ClothingStyle.street},
      {ClothingStyle.casual, ClothingStyle.minimalist},
      {ClothingStyle.business, ClothingStyle.formal},
      {ClothingStyle.business, ClothingStyle.elegant},
      {ClothingStyle.business, ClothingStyle.preppy},
      {ClothingStyle.formal, ClothingStyle.elegant},
      {ClothingStyle.vintage, ClothingStyle.bohemian},
      {ClothingStyle.vintage, ClothingStyle.elegant},
      {ClothingStyle.street, ClothingStyle.sporty},
      {ClothingStyle.preppy, ClothingStyle.casual},
      {ClothingStyle.preppy, ClothingStyle.elegant},
    };

    if (compatiblePairs.contains({a, b})) return 0.75;

    final conflictPairs = <Set<ClothingStyle>>{
      {ClothingStyle.sporty, ClothingStyle.formal},
      {ClothingStyle.street, ClothingStyle.formal},
      {ClothingStyle.bohemian, ClothingStyle.business},
      {ClothingStyle.bohemian, ClothingStyle.formal},
      {ClothingStyle.sporty, ClothingStyle.elegant},
    };

    if (conflictPairs.contains({a, b})) return 0.25;

    return 0.50;
  }

  /// 季节兼容性评分
  static double seasonCompatibility(List<Season> a, List<Season> b) {
    if (a.isEmpty || b.isEmpty) return 0.70;
    final intersection = a.toSet().intersection(b.toSet());
    if (intersection.isNotEmpty) return 1.0;

    // 相邻季节
    final adjacent = <Set<Season>>{
      {Season.spring, Season.summer},
      {Season.summer, Season.autumn},
      {Season.autumn, Season.winter},
      {Season.winter, Season.spring},
    };

    for (final s1 in a) {
      for (final s2 in b) {
        if (adjacent.contains({s1, s2})) return 0.60;
      }
    }
    return 0.30;
  }

  /// 场景兼容性评分
  static double sceneCompatibility(List<OutingScene> a, List<OutingScene> b) {
    if (a.isEmpty || b.isEmpty) return 0.70;
    final intersection = a.toSet().intersection(b.toSet());
    if (intersection.isNotEmpty) return 1.0;
    return 0.50;
  }

  // ============================================================
  //  Description Generators
  // ============================================================

  static String _describeColorLogic(
      List<(ColorTheme, ColorTheme)> pairs, ColorTheme baseColor) {
    final descriptions = <String>[];
    for (final (colorA, colorB) in pairs) {
      if (colorA == colorB) {
        descriptions.add('${colorA.displayName}同色系搭配，整体统一协调');
      } else if (colorA.group == ColorGroup.neutral ||
          colorB.group == ColorGroup.neutral) {
        final neutral = colorA.group == ColorGroup.neutral
            ? colorA.displayName
            : colorB.displayName;
        final accent = colorA.group == ColorGroup.neutral
            ? colorB.displayName
            : colorA.displayName;
        descriptions.add('$neutral中性色打底 + $accent点缀，经典百搭');
      } else if (colorA.group == colorB.group) {
        descriptions.add('${colorA.displayName}与${colorB.displayName}同色系邻近搭配，和谐自然');
      } else {
        final diff = (colorA.hueAngle - colorB.hueAngle).abs();
        final normalized = diff < 360 - diff ? diff : 360 - diff;
        if (normalized > 150) {
          descriptions.add('${colorA.displayName}与${colorB.displayName}互补撞色，大胆吸睛');
        } else {
          descriptions.add('${colorA.displayName}与${colorB.displayName}冷暖对比，层次分明');
        }
      }
    }
    return descriptions.take(2).join('；');
  }

  static String _describeStyleMatch(Set<ClothingStyle> styles) {
    if (styles.length == 1) {
      return '全套${styles.first.displayName}风格，统一感强';
    }
    final styleNames = styles.map((e) => e.displayName).join('+');
    return '$styleNames风格混搭，层次丰富';
  }

  // ============================================================
  //  Weather Based Outfit
  // ============================================================

  /// 根据天气生成 3 套场景穿搭推荐
  static List<OutfitRecommendation> generateWeatherOutfits(
    WeatherInfo weather,
    List<ClothingItem> allItems,
  ) {
    final temp = weather.temperature;
    final recommendedThickness = ClothingThickness.recommendedFor(temp);

    // 按厚度筛选合适衣物
    var suitableItems = allItems
        .where((item) => recommendedThickness.contains(item.thickness))
        .toList();

    // 如果太少了就放宽
    if (suitableItems.length < 5) {
      suitableItems = List.from(allItems);
    }

    // 下雨时优先防水材质
    if (weather.isRaining) {
      final waterproof = suitableItems.where((e) => _isWaterproof(e)).toList();
      if (waterproof.length >= 3) {
        suitableItems = waterproof;
      }
    }

    // 大风时确保有外套可选
    if (weather.windLevel == WindLevel.strong ||
        weather.windLevel == WindLevel.gale) {
      final existingOuter =
          suitableItems.where((e) => e.category == ClothingCategory.outerwear).toList();
      if (existingOuter.isEmpty) {
        final allOuterwear =
            allItems.where((e) => e.category == ClothingCategory.outerwear).toList();
        suitableItems.addAll(allOuterwear);
      }
    }

    // 3 个场景：通勤、逛街、约会
    final scenes = [OutingScene.commute, OutingScene.shopping, OutingScene.date];
    final outfits = <OutfitRecommendation>[];

    for (final scene in scenes) {
      final outfit = _generateSceneOutfit(scene, suitableItems, weather);
      if (outfit != null) outfits.add(outfit);
    }

    return outfits;
  }

  /// 为特定场景生成一套穿搭
  static OutfitRecommendation? _generateSceneOutfit(
    OutingScene scene,
    List<ClothingItem> items,
    WeatherInfo weather,
  ) {
    // 先找该场景的衣物
    var sceneItems = items.where((e) => e.scenes.contains(scene)).toList();
    if (sceneItems.length < 3) {
      sceneItems = List.from(items); // 放宽
    }

    // 确定类别组合
    List<ClothingCategory> categories;
    if (sceneItems.any((e) => e.category == ClothingCategory.dress)) {
      categories = [
        ClothingCategory.dress,
        ClothingCategory.outerwear,
        ClothingCategory.shoes,
        ClothingCategory.accessory,
      ];
    } else {
      categories = [
        ClothingCategory.top,
        ClothingCategory.bottom,
        ClothingCategory.outerwear,
        ClothingCategory.shoes,
        ClothingCategory.accessory,
      ];
    }

    final pickedItems = <ClothingItem>[];
    ColorTheme? baseColor;

    for (final category in categories) {
      final candidates = sceneItems.where((e) => e.category == category).toList();
      if (candidates.isEmpty) continue;

      // 评分
      final scored = candidates.map((item) {
        final sceneScore = item.scenes.contains(scene) ? 1.0 : 0.5;
        final colorScore = baseColor != null
            ? colorCompatibility(baseColor, item.color)
            : 0.5;
        final total = sceneScore * 0.4 + colorScore * 0.6;
        return (item: item, score: total);
      }).toList()
        ..sort((a, b) => b.score.compareTo(a.score));

      final picked = scored.first;
      pickedItems.add(picked.item);
      baseColor ??= picked.item.color;
    }

    if (pickedItems.length < 2) return null;

    final styles = pickedItems.map((e) => e.style).toSet();
    final colorPairs = <(ColorTheme, ColorTheme)>[];
    for (var i = 1; i < pickedItems.length; i++) {
      colorPairs.add((baseColor!, pickedItems[i].color));
    }
    final colorLogic = _describeColorLogic(colorPairs, baseColor!);
    final styleMatch = _describeStyleMatch(styles);

    return OutfitRecommendation(
      items: pickedItems,
      colorLogic: colorLogic,
      styleMatch: styleMatch,
      overallScore: 0.8,
      sceneTags: [scene],
    );
  }

  static bool _isWaterproof(ClothingItem item) {
    const waterproofKeywords = ['防水', '拒水', '尼龙', '皮革', '皮', '雨', '聚酯', '帆布'];
    final fabricLower = item.fabric.toLowerCase();
    return waterproofKeywords.any((k) => fabricLower.contains(k)) ||
        item.category == ClothingCategory.shoes;
  }
}
