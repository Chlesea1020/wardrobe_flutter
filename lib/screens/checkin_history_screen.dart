import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/daily_checkin.dart';
import '../services/checkin_store.dart';
import '../services/wardrobe_store.dart';
import '../services/image_store.dart';
import '../widgets/empty_state.dart';

class CheckInHistoryScreen extends StatelessWidget {
  const CheckInHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('打卡历史')),
      body: Consumer2<CheckInStore, WardrobeStore>(
        builder: (context, checkinStore, wardrobeStore, _) {
          if (checkinStore.checkIns.isEmpty) {
            return const EmptyState(
              icon: Icons.history,
              title: '还没有打卡记录',
              subtitle: '去打卡页面记录你的每日穿搭吧',
            );
          }

          final stats = checkinStore.recentStats();

          return CustomScrollView(
            slivers: [
              // 统计卡片
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primaryContainer,
                        Theme.of(context).colorScheme.secondaryContainer,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(
                        icon: Icons.camera_alt,
                        label: '总打卡',
                        value: '${checkinStore.checkIns.length}',
                      ),
                      _StatItem(
                        icon: Icons.date_range,
                        label: '近30天',
                        value: '${stats.count}',
                      ),
                      _StatItem(
                        icon: Icons.star,
                        label: '平均满意度',
                        value: stats.avgSatisfaction > 0
                            ? stats.avgSatisfaction.toStringAsFixed(1)
                            : '-',
                      ),
                    ],
                  ),
                ),
              ),
              // 打卡列表
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final checkIn = checkinStore.checkIns[index];
                    return _CheckInCard(
                      checkIn: checkIn,
                      wardrobeStore: wardrobeStore,
                      onDelete: () => checkinStore.delete(checkIn),
                    );
                  },
                  childCount: checkinStore.checkIns.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _CheckInCard extends StatelessWidget {
  final DailyCheckIn checkIn;
  final WardrobeStore wardrobeStore;
  final VoidCallback onDelete;

  const _CheckInCard({
    required this.checkIn,
    required this.wardrobeStore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 日期行
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  _formatDate(checkIn.date),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                // 满意度
                Text(
                  checkIn.satisfaction.starLabel,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 8),
                // 删除
                GestureDetector(
                  onTap: () => _confirmDelete(context),
                  child: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 场景和天气
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  avatar: Icon(checkIn.scene.icon, size: 14),
                  label: Text(checkIn.scene.displayName),
                ),
                if (checkIn.weather != null)
                  Chip(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(checkIn.weather!.weatherIcon, size: 14),
                    label: Text(
                      '${checkIn.weather!.temperature.round()}°C ${checkIn.weather!.weatherDescription}',
                    ),
                  ),
              ],
            ),
            // 关联衣物
            if (checkIn.itemIds.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: checkIn.itemIds.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final item = wardrobeStore.itemById(checkIn.itemIds[index]);
                    if (item == null) {
                      return Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.help_outline, size: 20),
                      );
                    }
                    return FutureBuilder<String?>(
                      future: ImageStore().imagePath(item.imagePath),
                      builder: (context, snapshot) {
                        if (item.imagePath != null &&
                            snapshot.hasData &&
                            snapshot.data != null) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(File(snapshot.data!),
                                width: 60, height: 60, fit: BoxFit.cover),
                          );
                        }
                        return Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: item.color.dartColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(item.category.icon, size: 20, color: item.color.dartColor),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
            // 打卡照片
            if (checkIn.outfitImagePaths.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: checkIn.outfitImagePaths.map((path) {
                  return FutureBuilder<String?>(
                    future: ImageStore().imagePath(path),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(File(snapshot.data!),
                              width: 70, height: 70, fit: BoxFit.cover),
                        );
                      }
                      return Container(
                        width: 70,
                        height: 70,
                        color: Colors.grey[200],
                      );
                    },
                  );
                }).toList(),
              ),
            ],
            // 备注
            if (checkIn.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(checkIn.note, style: Theme.of(context).textTheme.bodySmall),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除确认'),
        content: const Text('确定要删除这条打卡记录吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete();
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
