import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'enums.dart';
import 'weather_info.dart';

class DailyCheckIn {
  final String id;
  DateTime date;
  List<String> itemIds;
  WeatherInfo? weather;
  OutingScene scene;
  Satisfaction satisfaction;
  String note;
  List<String> outfitImagePaths;

  DailyCheckIn({
    String? id,
    DateTime? date,
    List<String>? itemIds,
    this.weather,
    this.scene = OutingScene.commute,
    this.satisfaction = Satisfaction.three,
    this.note = '',
    List<String>? outfitImagePaths,
  })  : id = id ?? const Uuid().v4(),
        date = date ?? DateTime.now(),
        itemIds = itemIds ?? [],
        outfitImagePaths = outfitImagePaths ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'itemIds': itemIds,
      'weather': weather?.toJson(),
      'scene': scene.name,
      'satisfaction': satisfaction.value,
      'note': note,
      'outfitImagePaths': outfitImagePaths,
    };
  }

  factory DailyCheckIn.fromJson(Map<String, dynamic> json) {
    return DailyCheckIn(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      itemIds: (json['itemIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      weather: json['weather'] != null
          ? WeatherInfo.fromJson(json['weather'] as Map<String, dynamic>)
          : null,
      scene: OutingScene.values.firstWhere(
        (e) => e.name == json['scene'],
        orElse: () => OutingScene.commute,
      ),
      satisfaction: Satisfaction.values.firstWhere(
        (e) => e.value == json['satisfaction'],
        orElse: () => Satisfaction.three,
      ),
      note: json['note'] as String? ?? '',
      outfitImagePaths: (json['outfitImagePaths'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  static List<DailyCheckIn> fromJsonList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((e) => DailyCheckIn.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String toJsonList(List<DailyCheckIn> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }
}
