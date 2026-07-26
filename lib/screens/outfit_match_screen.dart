import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/clothing_item.dart';
import '../models/outfit_recommendation.dart';
import '../services/wardrobe_store.dart';
import '../services/outfit_matcher.dart';
import '../services/image_store.dart';
import '../widgets/empty_state.dart';
import 'item_detail_screen.dart';

/// 搭配 Tab 入口页 - 选择单品后生成搭配
class OutfitMatchEntryScreen extends StatelessWidget {
  const OutfitMatchEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('智能搭配')),
      body: Consumer<WardrobeStore>(
        builder: (context, store, _) {
          if (store.items.isEmpty) {
            return const EmptyState(
              icon: Icons.auto_awesome,
              title: '还没有衣物可搭配',
              subtitle: '先去衣橱添加几件衣物吧',
            );
          }
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primaryContainer,
                      Theme.of(context).colorScheme.tertiaryContainer,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '选择一件衣物，AI 自动生成 3~4 套完整搭配',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: store.items.length,
                  itemBuilder: (context, index) {
                    final item = store.items[index];
                    return _ItemPickCard(
                      item: item,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              OutfitMatchScreen(selectedItem: item),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ItemPickCard extends StatelessWidget {
  final ClothingItem item;
  final VoidCallback onTap;

  const _ItemPickCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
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
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                item.name.isNotEmpty ? item.name : item.category.displayName,
                style: Theme.of(context).textTheme.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 搭配结果页
class OutfitMatchScreen extends StatelessWidget {
  final ClothingItem selectedItem;

  const OutfitMatchScreen({super.key, required this.selectedItem});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('搭配「${selectedItem.name.isNotEmpty ? selectedItem.name : selectedItem.category.displayName}」'),
      ),
      body: Consumer<WardrobeStore>(
        builder: (context, store, _) {
          final outfits = OutfitMatcher.generateOutfits(
            selectedItem,
            store.items,
          );

          if (outfits.isEmpty) {
            return const EmptyState(
              icon: Icons.auto_awesome,
              title: '无法生成搭配',
              subtitle: '衣橱中需要至少有其他类别的衣物才能搭配',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: outfits.length,
            itemBuilder: (context, index) {
              return _OutfitCard(
                outfit: outfits[index],
                index: index,
              );
            },
          );
        },
      ),
    );
  }
}

class _OutfitCard extends StatelessWidget {
  final OutfitRecommendation outfit;
  final int index;

  const _OutfitCard({required this.outfit, required this.index});

  @override
  Widget build(BuildContext context) {
    final scorePercent = (outfit.overallScore * 100).round();
    final scoreColor = scorePercent >= 80
        ? Colors.green
        : scorePercent >= 60
            ? Colors.orange
            : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题行
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '方案 ${index + 1}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scoreColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, size: 14, color: scoreColor),
                      const SizedBox(width: 4),
                      Text(
                        '$scorePercent%',
                        style: TextStyle(
                          color: scoreColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 单品横向列表
            SizedBox(
              height: 130,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: outfit.items.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return _OutfitItemTile(item: outfit.items[index]);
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
            // 风格匹配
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
            if (outfit.sceneTags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: outfit.sceneTags
                    .map((s) => Chip(
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          avatar: Icon(s.icon, size: 14),
                          label: Text(s.displayName),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OutfitItemTile extends StatelessWidget {
  final ClothingItem item;

  const _OutfitItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ItemDetailScreen(item: item),
        ),
      ),
      child: SizedBox(
        width: 90,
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
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: item.color.dartColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.name.isNotEmpty ? item.name : item.category.displayName,
              style: Theme.of(context).textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
