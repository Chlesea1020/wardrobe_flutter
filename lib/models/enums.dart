import 'package:flutter/material.dart';

// ============================================================
//  Clothing Category
// ============================================================

enum ClothingCategory {
  top,
  bottom,
  outerwear,
  shoes,
  accessory,
  dress;

  String get displayName {
    switch (this) {
      case ClothingCategory.top:
        return '上衣';
      case ClothingCategory.bottom:
        return '下装';
      case ClothingCategory.outerwear:
        return '外套';
      case ClothingCategory.shoes:
        return '鞋履';
      case ClothingCategory.accessory:
        return '配饰';
      case ClothingCategory.dress:
        return '连衣裙';
    }
  }

  IconData get icon {
    switch (this) {
      case ClothingCategory.top:
        return Icons.checkroom;
      case ClothingCategory.bottom:
        return Icons.accessibility_new;
      case ClothingCategory.outerwear:
        return Icons.ac_unit;
      case ClothingCategory.shoes:
        return Icons.directions_walk;
      case ClothingCategory.accessory:
        return Icons.watch;
      case ClothingCategory.dress:
        return Icons.person;
    }
  }

  /// 搭配时哪些类别可以组合在一起
  static bool complementary(ClothingCategory a, ClothingCategory b) {
    if (a == b) return false;
    // 连衣裙与上衣/下装互斥
    if (a == ClothingCategory.dress &&
        (b == ClothingCategory.top || b == ClothingCategory.bottom)) return false;
    if (b == ClothingCategory.dress &&
        (a == ClothingCategory.top || a == ClothingCategory.bottom)) return false;
    return true;
  }
}

// ============================================================
//  Color Theme
// ============================================================

enum ColorGroup { neutral, warm, cool }

enum ColorTheme {
  black,
  white,
  gray,
  navy,
  beige,
  brown,
  khaki,
  red,
  orange,
  yellow,
  green,
  teal,
  blue,
  purple,
  pink,
  multicolor;

  String get displayName {
    switch (this) {
      case ColorTheme.black:
        return '黑色';
      case ColorTheme.white:
        return '白色';
      case ColorTheme.gray:
        return '灰色';
      case ColorTheme.navy:
        return '藏青';
      case ColorTheme.beige:
        return '米色';
      case ColorTheme.brown:
        return '棕色';
      case ColorTheme.khaki:
        return '卡其';
      case ColorTheme.red:
        return '红色';
      case ColorTheme.orange:
        return '橙色';
      case ColorTheme.yellow:
        return '黄色';
      case ColorTheme.green:
        return '绿色';
      case ColorTheme.teal:
        return '青色';
      case ColorTheme.blue:
        return '蓝色';
      case ColorTheme.purple:
        return '紫色';
      case ColorTheme.pink:
        return '粉色';
      case ColorTheme.multicolor:
        return '花色';
    }
  }

  Color get dartColor {
    switch (this) {
      case ColorTheme.black:
        return const Color(0xFF1F1F1F);
      case ColorTheme.white:
        return const Color(0xFFF5F5F5);
      case ColorTheme.gray:
        return const Color(0xFF808088);
      case ColorTheme.navy:
        return const Color(0xFF1A3366);
      case ColorTheme.beige:
        return const Color(0xFFEBDFC0);
      case ColorTheme.brown:
        return const Color(0xFF664326);
      case ColorTheme.khaki:
        return const Color(0xFFB39966);
      case ColorTheme.red:
        return const Color(0xFFCC3333);
      case ColorTheme.orange:
        return const Color(0xFFE68026);
      case ColorTheme.yellow:
        return const Color(0xFFE6CC26);
      case ColorTheme.green:
        return const Color(0xFF33A64D);
      case ColorTheme.teal:
        return const Color(0xFF1A9999);
      case ColorTheme.blue:
        return const Color(0xFF2666CC);
      case ColorTheme.purple:
        return const Color(0xFF8040A6);
      case ColorTheme.pink:
        return const Color(0xFFE68CA6);
      case ColorTheme.multicolor:
        return const Color(0xFFB38CA6);
    }
  }

  ColorGroup get group {
    switch (this) {
      case ColorTheme.black:
      case ColorTheme.white:
      case ColorTheme.gray:
      case ColorTheme.navy:
      case ColorTheme.beige:
      case ColorTheme.brown:
      case ColorTheme.khaki:
      case ColorTheme.multicolor:
        return ColorGroup.neutral;
      case ColorTheme.red:
      case ColorTheme.orange:
      case ColorTheme.yellow:
      case ColorTheme.pink:
        return ColorGroup.warm;
      case ColorTheme.green:
      case ColorTheme.teal:
      case ColorTheme.blue:
      case ColorTheme.purple:
        return ColorGroup.cool;
    }
  }

  /// 色相环角度 (0~360)，-1 表示无明显色相
  double get hueAngle {
    switch (this) {
      case ColorTheme.black:
      case ColorTheme.white:
      case ColorTheme.gray:
      case ColorTheme.beige:
      case ColorTheme.brown:
      case ColorTheme.khaki:
      case ColorTheme.multicolor:
        return -1;
      case ColorTheme.navy:
        return 220;
      case ColorTheme.red:
        return 0;
      case ColorTheme.orange:
        return 30;
      case ColorTheme.yellow:
        return 55;
      case ColorTheme.green:
        return 120;
      case ColorTheme.teal:
        return 175;
      case ColorTheme.blue:
        return 210;
      case ColorTheme.purple:
        return 275;
      case ColorTheme.pink:
        return 330;
    }
  }
}

// ============================================================
//  Clothing Style
// ============================================================

enum ClothingStyle {
  casual,
  business,
  formal,
  street,
  sporty,
  vintage,
  minimalist,
  bohemian,
  preppy,
  elegant;

  String get displayName {
    switch (this) {
      case ClothingStyle.casual:
        return '休闲';
      case ClothingStyle.business:
        return '商务';
      case ClothingStyle.formal:
        return '正式';
      case ClothingStyle.street:
        return '街头';
      case ClothingStyle.sporty:
        return '运动';
      case ClothingStyle.vintage:
        return '复古';
      case ClothingStyle.minimalist:
        return '极简';
      case ClothingStyle.bohemian:
        return '波西米亚';
      case ClothingStyle.preppy:
        return '学院';
      case ClothingStyle.elegant:
        return '优雅';
    }
  }

  IconData get icon {
    switch (this) {
      case ClothingStyle.casual:
        return Icons.checkroom;
      case ClothingStyle.business:
        return Icons.work;
      case ClothingStyle.formal:
        return Icons.star;
      case ClothingStyle.street:
        return Icons.local_fire_department;
      case ClothingStyle.sporty:
        return Icons.directions_run;
      case ClothingStyle.vintage:
        return Icons.history;
      case ClothingStyle.minimalist:
        return Icons.circle;
      case ClothingStyle.bohemian:
        return Icons.grass;
      case ClothingStyle.preppy:
        return Icons.school;
      case ClothingStyle.elegant:
        return Icons.auto_awesome;
    }
  }
}

// ============================================================
//  Season
// ============================================================

enum Season {
  spring,
  summer,
  autumn,
  winter;

  String get displayName {
    switch (this) {
      case Season.spring:
        return '春季';
      case Season.summer:
        return '夏季';
      case Season.autumn:
        return '秋季';
      case Season.winter:
        return '冬季';
    }
  }

  IconData get icon {
    switch (this) {
      case Season.spring:
        return Icons.eco;
      case Season.summer:
        return Icons.wb_sunny;
      case Season.autumn:
        return Icons.park;
      case Season.winter:
        return Icons.ac_unit;
    }
  }
}

// ============================================================
//  Wear Frequency
// ============================================================

enum WearFrequency {
  rarely,
  occasional,
  regular,
  frequent;

  String get displayName {
    switch (this) {
      case WearFrequency.rarely:
        return '很少穿';
      case WearFrequency.occasional:
        return '偶尔穿';
      case WearFrequency.regular:
        return '经常穿';
      case WearFrequency.frequent:
        return '频繁穿';
    }
  }

  double get score {
    switch (this) {
      case WearFrequency.rarely:
        return 0.3;
      case WearFrequency.occasional:
        return 0.6;
      case WearFrequency.regular:
        return 0.8;
      case WearFrequency.frequent:
        return 1.0;
    }
  }
}

// ============================================================
//  Outing Scene
// ============================================================

enum OutingScene {
  commute,
  shopping,
  date,
  travel,
  party,
  exercise;

  String get displayName {
    switch (this) {
      case OutingScene.commute:
        return '通勤';
      case OutingScene.shopping:
        return '逛街';
      case OutingScene.date:
        return '约会';
      case OutingScene.travel:
        return '旅行';
      case OutingScene.party:
        return '聚会';
      case OutingScene.exercise:
        return '运动';
    }
  }

  IconData get icon {
    switch (this) {
      case OutingScene.commute:
        return Icons.work;
      case OutingScene.shopping:
        return Icons.shopping_bag;
      case OutingScene.date:
        return Icons.favorite;
      case OutingScene.travel:
        return Icons.flight;
      case OutingScene.party:
        return Icons.celebration;
      case OutingScene.exercise:
        return Icons.directions_run;
    }
  }
}

// ============================================================
//  Clothing Thickness
// ============================================================

enum ClothingThickness {
  sheer,
  light,
  medium,
  heavy,
  veryHeavy;

  String get displayName {
    switch (this) {
      case ClothingThickness.sheer:
        return '轻薄';
      case ClothingThickness.light:
        return '薄款';
      case ClothingThickness.medium:
        return '适中';
      case ClothingThickness.heavy:
        return '厚款';
      case ClothingThickness.veryHeavy:
        return '加厚';
    }
  }

  /// 适合的温度范围 (摄氏度)
  (double, double) get tempRange {
    switch (this) {
      case ClothingThickness.sheer:
        return (28, 50);
      case ClothingThickness.light:
        return (22, 35);
      case ClothingThickness.medium:
        return (15, 25);
      case ClothingThickness.heavy:
        return (5, 18);
      case ClothingThickness.veryHeavy:
        return (-20, 10);
    }
  }

  static List<ClothingThickness> recommendedFor(double temp) {
    List<ClothingThickness> result = [];
    for (final t in ClothingThickness.values) {
      final (min, max) = t.tempRange;
      if (temp >= min && temp <= max) {
        result.add(t);
      }
    }
    return result.isEmpty ? [ClothingThickness.medium] : result;
  }
}

// ============================================================
//  Satisfaction
// ============================================================

enum Satisfaction {
  one(1),
  two(2),
  three(3),
  four(4),
  five(5);

  final int value;
  const Satisfaction(this.value);

  String get starLabel => '\u2605' * value + '\u2606' * (5 - value);

  String get displayName {
    switch (value) {
      case 1:
        return '不满意';
      case 2:
        return '一般偏下';
      case 3:
        return '还行';
      case 4:
        return '满意';
      case 5:
        return '非常满意';
      default:
        return '';
    }
  }
}

// ============================================================
//  Wind Level
// ============================================================

enum WindLevel {
  calm,
  light,
  moderate,
  strong,
  gale;

  static WindLevel fromSpeed(double speed) {
    if (speed < 6) return WindLevel.calm;
    if (speed < 12) return WindLevel.light;
    if (speed < 20) return WindLevel.moderate;
    if (speed < 29) return WindLevel.strong;
    return WindLevel.gale;
  }

  String get displayName {
    switch (this) {
      case WindLevel.calm:
        return '无风';
      case WindLevel.light:
        return '微风';
      case WindLevel.moderate:
        return '中风';
      case WindLevel.strong:
        return '大风';
      case WindLevel.gale:
        return '狂风';
    }
  }
}
