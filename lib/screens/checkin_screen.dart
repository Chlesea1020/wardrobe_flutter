import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/clothing_item.dart';
import '../models/daily_checkin.dart';
import '../models/enums.dart';
import '../models/weather_info.dart';
import '../services/wardrobe_store.dart';
import '../services/checkin_store.dart';
import '../services/image_store.dart';
import '../services/weather_service.dart';
import 'checkin_history_screen.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  OutingScene _scene = OutingScene.commute;
  Satisfaction _satisfaction = Satisfaction.three;
  final _noteController = TextEditingController();
  final Set<String> _selectedItemIds = {};
  final List<String> _outfitImagePaths = [];
  WeatherInfo? _weather;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadWeather() async {
    try {
      final w = await WeatherService().fetchGuangzhouWeather();
      setState(() => _weather = w);
    } catch (_) {
      // 静默失败
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('穿搭打卡'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CheckInHistoryScreen()),
            ),
          ),
        ],
      ),
      body: Consumer2<WardrobeStore, CheckInStore>(
        builder: (context, wardrobe, checkin, _) {
          final todayCheckIn = checkin.todayCheckIn;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (todayCheckIn != null)
                  _buildAlreadyCheckedIn(context, todayCheckIn)
                else ...[
                  // 天气信息
                  if (_weather != null) _buildWeatherInfo(context),
                  const SizedBox(height: 16),
                  // 选择衣物
                  Text('选择今日穿搭单品', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  if (wardrobe.items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('衣橱是空的，请先添加衣物', style: TextStyle(color: Colors.grey)),
                    )
                  else
                    _buildItemSelector(context, wardrobe.items),
                  const SizedBox(height: 16),
                  // 场景
                  Text('出行场景', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: OutingScene.values.map((s) {
                      return ChoiceChip(
                        label: Text(s.displayName),
                        selected: _scene == s,
                        onSelected: (_) => setState(() => _scene = s),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  // 满意度
                  Text('满意度', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Row(
                    children: Satisfaction.values.map((s) {
                      return GestureDetector(
                        onTap: () => setState(() => _satisfaction = s),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            s.starLabel,
                            style: TextStyle(
                              fontSize: 28,
                              color: s.value <= _satisfaction.value
                                  ? Colors.amber
                                  : Colors.grey[300],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _satisfaction.displayName,
                    style: TextStyle(color: Theme.of(context).colorScheme.outline),
                  ),
                  const SizedBox(height: 16),
                  // 打卡照片
                  Text('打卡照片', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  _buildPhotoSection(),
                  const SizedBox(height: 16),
                  // 备注
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: '今日穿搭心得',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // 打卡按钮
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _checkIn,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('打卡'),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAlreadyCheckedIn(BuildContext context, DailyCheckIn checkIn) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 64, color: Colors.green),
          const SizedBox(height: 16),
          Text('今天已打卡', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('满意度: ${checkIn.satisfaction.starLabel}'),
          if (checkIn.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(checkIn.note),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CheckInHistoryScreen()),
            ),
            icon: const Icon(Icons.history),
            label: const Text('查看历史记录'),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherInfo(BuildContext context) {
    final w = _weather!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(w.weatherIcon, size: 32, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${w.temperature.round()}°C ${w.weatherDescription}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${w.windLevel.displayName}  湿度${w.humidity}%  降水概率${w.precipitationProb}%',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemSelector(BuildContext context, List<ClothingItem> items) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final isSelected = _selectedItemIds.contains(item.id);
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedItemIds.remove(item.id);
                } else {
                  _selectedItemIds.add(item.id);
                }
              });
            },
            child: Container(
              width: 70,
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Stack(
                  children: [
                    FutureBuilder<String?>(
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
                    if (isSelected)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, size: 12, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ..._outfitImagePaths.map((path) => _buildPhotoThumb(path)),
        GestureDetector(
          onTap: _pickPhoto,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.add_a_photo, color: Theme.of(context).colorScheme.outline),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoThumb(String path) {
    return FutureBuilder<String?>(
      future: ImageStore().imagePath(path),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(File(snapshot.data!),
                width: 80, height: 80, fit: BoxFit.cover),
          );
        }
        return Container(
          width: 80,
          height: 80,
          color: Colors.grey[200],
        );
      },
    );
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 70,
    );
    if (xFile == null) return;

    final bytes = await xFile.readAsBytes();
    final savedPath = await ImageStore().saveImage(Uint8List.fromList(bytes));
    if (savedPath != null) {
      setState(() => _outfitImagePaths.add(savedPath));
    }
  }

  Future<void> _checkIn() async {
    setState(() => _isSaving = true);
    try {
      final checkIn = DailyCheckIn(
        date: DateTime.now(),
        itemIds: _selectedItemIds.toList(),
        weather: _weather,
        scene: _scene,
        satisfaction: _satisfaction,
        note: _noteController.text.trim(),
        outfitImagePaths: _outfitImagePaths,
      );
      await context.read<CheckInStore>().add(checkIn);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('打卡成功')),
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('打卡失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
