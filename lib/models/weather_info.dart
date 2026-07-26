import 'package:flutter/material.dart';
import 'enums.dart';

class WeatherInfo {
  final double temperature;
  final double feelsLike;
  final double maxTemp;
  final double minTemp;
  final int humidity;
  final double precipitation;
  final int precipitationProb;
  final double windSpeed;
  final int weatherCode;
  final bool isRaining;
  final WindLevel windLevel;

  WeatherInfo({
    required this.temperature,
    required this.feelsLike,
    required this.maxTemp,
    required this.minTemp,
    required this.humidity,
    required this.precipitation,
    required this.precipitationProb,
    required this.windSpeed,
    required this.weatherCode,
    required this.isRaining,
    required this.windLevel,
  });

  String get weatherDescription {
    switch (weatherCode) {
      case 0:
        return '晴';
      case 1:
      case 2:
      case 3:
        return '多云';
      case 45:
      case 48:
        return '雾';
      case 51:
      case 53:
      case 55:
        return '毛毛雨';
      case 56:
      case 57:
        return '冻雨';
      case 61:
      case 63:
      case 65:
        return '雨';
      case 66:
      case 67:
        return '冻雨';
      case 71:
      case 73:
      case 75:
        return '雪';
      case 77:
        return '雪粒';
      case 80:
      case 81:
      case 82:
        return '阵雨';
      case 85:
      case 86:
        return '阵雪';
      case 95:
        return '雷暴';
      case 96:
      case 99:
        return '雷暴冰雹';
      default:
        return '未知';
    }
  }

  IconData get weatherIcon {
    switch (weatherCode) {
      case 0:
        return Icons.wb_sunny;
      case 1:
      case 2:
        return Icons.wb_cloudy;
      case 3:
        return Icons.cloud;
      case 45:
      case 48:
        return Icons.foggy;
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return Icons.grain;
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
        return Icons.umbrella;
      case 71:
      case 73:
      case 75:
      case 77:
        return Icons.ac_unit;
      case 80:
      case 81:
      case 82:
        return Icons.water_drop;
      case 85:
      case 86:
        return Icons.ac_unit;
      case 95:
      case 96:
      case 99:
        return Icons.thunderstorm;
      default:
        return Icons.cloud;
    }
  }

  String get outfitAdvice {
    List<String> parts = [];
    if (temperature >= 28) {
      parts.add('炎热，穿轻薄透气衣物');
    } else if (temperature >= 22) {
      parts.add('温暖，短袖薄裤即可');
    } else if (temperature >= 15) {
      parts.add('凉爽，建议薄外套');
    } else if (temperature >= 8) {
      parts.add('偏冷，需穿厚外套');
    } else {
      parts.add('寒冷，需穿羽绒服或大衣');
    }
    if (isRaining || precipitationProb >= 50) {
      parts.add('有雨，注意防水鞋和外套');
    }
    if (windLevel == WindLevel.strong || windLevel == WindLevel.gale) {
      parts.add('风力较大，建议防风外套');
    }
    return parts.join('；');
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'feelsLike': feelsLike,
      'maxTemp': maxTemp,
      'minTemp': minTemp,
      'humidity': humidity,
      'precipitation': precipitation,
      'precipitationProb': precipitationProb,
      'windSpeed': windSpeed,
      'weatherCode': weatherCode,
      'isRaining': isRaining,
      'windLevel': windLevel.name,
    };
  }

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    return WeatherInfo(
      temperature: (json['temperature'] as num).toDouble(),
      feelsLike: (json['feelsLike'] as num).toDouble(),
      maxTemp: (json['maxTemp'] as num).toDouble(),
      minTemp: (json['minTemp'] as num).toDouble(),
      humidity: json['humidity'] as int,
      precipitation: (json['precipitation'] as num).toDouble(),
      precipitationProb: json['precipitationProb'] as int,
      windSpeed: (json['windSpeed'] as num).toDouble(),
      weatherCode: json['weatherCode'] as int,
      isRaining: json['isRaining'] as bool,
      windLevel: WindLevel.values.firstWhere(
        (e) => e.name == json['windLevel'],
        orElse: () => WindLevel.calm,
      ),
    );
  }
}
