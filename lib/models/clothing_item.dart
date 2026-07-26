import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'enums.dart';

class ClothingItem {
  final String id;
  String name;
  ClothingCategory category;
  ColorTheme color;
  ClothingStyle style;
  List<Season> seasons;
  String fabric;
  WearFrequency frequency;
  List<OutingScene> scenes;
  ClothingThickness thickness;
  String? imagePath; // 本地图片文件名
  String note;
  DateTime createdAt;

  ClothingItem({
    String? id,
    this.name = '',
    this.category = ClothingCategory.top,
    this.color = ColorTheme.black,
    this.style = ClothingStyle.casual,
    List<Season>? seasons,
    this.fabric = '',
    this.frequency = WearFrequency.occasional,
    List<OutingScene>? scenes,
    this.thickness = ClothingThickness.medium,
    this.imagePath,
    this.note = '',
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        seasons = seasons ?? [],
        scenes = scenes ?? [],
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'color': color.name,
      'style': style.name,
      'seasons': seasons.map((s) => s.name).toList(),
      'fabric': fabric,
      'frequency': frequency.name,
      'scenes': scenes.map((s) => s.name).toList(),
      'thickness': thickness.name,
      'imagePath': imagePath,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      category: ClothingCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ClothingCategory.top,
      ),
      color: ColorTheme.values.firstWhere(
        (e) => e.name == json['color'],
        orElse: () => ColorTheme.black,
      ),
      style: ClothingStyle.values.firstWhere(
        (e) => e.name == json['style'],
        orElse: () => ClothingStyle.casual,
      ),
      seasons: (json['seasons'] as List<dynamic>?)
              ?.map((s) => Season.values.firstWhere(
                    (e) => e.name == s,
                    orElse: () => Season.spring,
                  ))
              .toList() ??
          [],
      fabric: json['fabric'] as String? ?? '',
      frequency: WearFrequency.values.firstWhere(
        (e) => e.name == json['frequency'],
        orElse: () => WearFrequency.occasional,
      ),
      scenes: (json['scenes'] as List<dynamic>?)
              ?.map((s) => OutingScene.values.firstWhere(
                    (e) => e.name == s,
                    orElse: () => OutingScene.commute,
                  ))
              .toList() ??
          [],
      thickness: ClothingThickness.values.firstWhere(
        (e) => e.name == json['thickness'],
        orElse: () => ClothingThickness.medium,
      ),
      imagePath: json['imagePath'] as String?,
      note: json['note'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  static List<ClothingItem> fromJsonList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => ClothingItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String toJsonList(List<ClothingItem> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClothingItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
