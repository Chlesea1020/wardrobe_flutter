import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_info.dart';
import '../models/enums.dart';

/// 天气服务 - 使用 Open-Meteo 免费 API (无需 API Key)
class WeatherService {
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  // 广州坐标
  static const double _latitude = 23.13;
  static const double _longitude = 113.26;

  /// 获取广州当前天气
  Future<WeatherInfo> fetchGuangzhouWeather() async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$_latitude&longitude=$_longitude'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m'
      '&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max'
      '&timezone=Asia%2FShanghai&forecast_days=1',
    );

    final response = await http.get(url).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode != 200) {
      throw Exception('Weather API error: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return _parseWeather(decoded);
  }

  WeatherInfo _parseWeather(Map<String, dynamic> data) {
    final current = data['current'] as Map<String, dynamic>;
    final daily = data['daily'] as Map<String, dynamic>;

    final precipProb =
        (daily['precipitation_probability_max'] as List<dynamic>?)?.first ?? 0;
    final isRaining =
        (current['precipitation'] as num).toDouble() > 0 || (precipProb as num).toInt() >= 60;
    final windSpeed = (current['wind_speed_10m'] as num).toDouble();

    return WeatherInfo(
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      maxTemp: ((daily['temperature_2m_max'] as List<dynamic>?)?.first as num?)?.toDouble() ??
          (current['temperature_2m'] as num).toDouble(),
      minTemp: ((daily['temperature_2m_min'] as List<dynamic>?)?.first as num?)?.toDouble() ??
          (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      precipitation: (current['precipitation'] as num).toDouble(),
      precipitationProb: (precipProb as num).toInt(),
      windSpeed: windSpeed,
      weatherCode: (current['weather_code'] as num).toInt(),
      isRaining: isRaining,
      windLevel: WindLevel.fromSpeed(windSpeed),
    );
  }
}
