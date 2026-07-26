import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/clothing_item.dart';
import '../models/outfit_recommendation.dart';
import '../models/weather_info.dart';
import '../services/wardrobe_store.dart';
import '../services/weather_service.dart';
import '../services/outfit_matcher.dart';
import '../services/image_store.dart';
import '../widgets/empty_state.dart';

class WeatherOutfitScreen extends StatefulWidget {
  const WeatherOutfitScreen({super.key});

  @override
  State<WeatherOutfitScreen> createState() => _WeatherOutfitScreenState();
}

class _WeatherOutfitScreenState extends State<WeatherOutfitScreen> {
  WeatherInfo? _weather;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final weather = await WeatherService().fetchGuangzhouWeather();
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('天气穿搭'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchWeather,
          ),
        ],
      ),
      body: Consumer<WardrobeStore>(
        builder: (context, store, _) {
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('天气获取失败', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _fetchWeather, child: const Text('重试')),
                ],
              ),
            );
          }
          if (_weather == null) {
            return const Center(child: Text('正在获取天气...'));
          }

          final outfits = OutfitMatcher.generateWeatherOutfits(_weather!, store.items);

          return RefreshIndicator(
            onRefresh: _fetchWeather,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildWeatherCard(context),
                const SizedBox(height: 16),
                if (store.items.isEmpty)
                  const EmptyState(
                    icon: Icons.checkroom,
                    title: '衣橱还是空的',
                    subtitle: '添加衣物后才能生成天气穿搭推荐',
                  )
                else if (outfits.isEmpty)
                  const EmptyState(
                    icon: Icons.auto_awesome,
                    title: '暂无合适的搭配',
                    subtitle: '尝试添加更多不同类别的衣物',
                  )
                else
                  ...outfits.map((outfit) => _WeatherOutfitCard(
                        outfit: outfit,
                        weather: _weather!,
                      )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeatherCard(BuildContext context) {
    final w = _weather!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.tertiary,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(w.weatherIcon, size: 48, color: Colors.white),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${w.temperature.round()}°C',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    w.weatherDescription,
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
              const Spacer(),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('广州', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  Text('Asia/Shanghai',
                      style: TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 详细信息行
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _WeatherDetail(
                icon: Icons.thermostat,
                label: '体感',
                value: '${w.feelsLike.round()}°C',
              ),
              _WeatherDetail(
                icon: Icons.water_drop,
                label: '湿度',
                value: '${w.humidity}%',
              ),
              _WeatherDetail(
                icon: Icons.air,
                label: w.windLevel.displayName,
                value: '${w.windSpeed.round()}km/h',
              ),
              _WeatherDetail(
                icon: Icons.umbrella,
                label: '降水概率',
                value: '${w.precipitationProb}%',
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white24),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  w.outfitAdvice,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeatherDetail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _WeatherDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}

class _WeatherOutfitCard extends StatelessWidget {
  final OutfitRecommendation outfit;
  final WeatherInfo weather;

  const _WeatherOutfitCard({required this.outfit, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 场景标签
            Row(
              children: [
                if (outfit.sceneTags.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(outfit.sceneTags.first.icon, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${outfit.sceneTags.first.displayName}推荐',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Spacer(),
                if (weather.isRaining)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.water_drop, size: 12, color: Colors.blue),
                        SizedBox(width: 4),
                        Text('雨天防水', style: TextStyle(fontSize: 11, color: Colors.blue)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // 单品横向列表
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: outfit.items.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return _buildItemTile(context, outfit.items[index]);
                },
              ),
            ),
            const SizedBox(height: 12),
            // 色彩逻辑
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.palette, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      outfit.colorLogic,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.brush, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      outfit.styleMatch,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemTile(BuildContext context, ClothingItem item) {
    return SizedBox(
      width: 85,
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: FutureBuilder<String?>(
                future: ImageStore().imagePath(item.imagePath),
                builder: (context, snapshot) {
                  if (item.imagePath != null &&
                      snapshot.hasData &&
                      snapshot.data != null) {
                    return Image.file(File(snapshot.data!), fit: BoxFit.cover);
                  }
                  return Container(
                    color: item.color.dartColor.withOpacity(0.15),
                    child: Center(
                      child: Icon(item.category.icon, color: item.color.dartColor),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.category.displayName,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          Text(
            item.name.isNotEmpty ? item.name : '',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
