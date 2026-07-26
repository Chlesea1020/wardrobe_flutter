import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/clothing_item.dart';
import '../models/enums.dart';
import '../services/wardrobe_store.dart';
import '../services/image_store.dart';
import '../widgets/empty_state.dart';
import 'add_edit_item_screen.dart';
import 'item_detail_screen.dart';
import 'filter_screen.dart';

class WardrobeScreen extends StatelessWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的衣橱'),
        actions: [
          Consumer<WardrobeStore>(builder: (context, store, _) {
            return IconButton(
              icon: Icon(
                store.filterCriteria.isEmpty
                    ? Icons.filter_list
                    : Icons.filter_list_off,
              ),
              onPressed: () => _showFilter(context),
            );
          }),
        ],
      ),
      body: Consumer<WardrobeStore>(
        builder: (context, store, _) {
          if (store.items.isEmpty) {
            return EmptyState(
              icon: Icons.checkroom,
              title: '衣橱还是空的',
              subtitle: '添加你的第一件衣物吧',
              actionLabel: '添加衣物',
              onAction: () => _navigateToAdd(context),
            );
          }

          final items = store.filteredItems;
          return CustomScrollView(
            slivers: [
              // 统计卡片
              SliverToBoxAdapter(child: _buildStatsCard(context, store)),
              // 分类快筛
              SliverToBoxAdapter(child: _buildCategoryChips(context, store)),
              // 衣物网格
              if (items.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Text('没有匹配的衣物', style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _ClothingCard(
                        item: items[index],
                        onTap: () => _navigateToDetail(context, items[index]),
                      ),
                      childCount: items.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAdd(context),
        icon: const Icon(Icons.add),
        label: const Text('添加'),
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context, WardrobeStore store) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatColumn(
            label: '总单品',
            value: '${store.totalCount}',
            icon: Icons.checkroom,
          ),
          _StatColumn(
            label: '上衣',
            value: '${store.countByCategory[ClothingCategory.top] ?? 0}',
            icon: Icons.checkroom,
          ),
          _StatColumn(
            label: '下装',
            value: '${store.countByCategory[ClothingCategory.bottom] ?? 0}',
            icon: Icons.accessibility_new,
          ),
          _StatColumn(
            label: '外套',
            value: '${store.countByCategory[ClothingCategory.outerwear] ?? 0}',
            icon: Icons.ac_unit,
          ),
          _StatColumn(
            label: '鞋履',
            value: '${store.countByCategory[ClothingCategory.shoes] ?? 0}',
            icon: Icons.directions_walk,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(BuildContext context, WardrobeStore store) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _CategoryChip(
            label: '全部',
            selected: store.filterCriteria.categories.isEmpty,
            onTap: () {
              store.filterCriteria.categories.clear();
              store.notifyFilterChanged();
            },
          ),
          ...ClothingCategory.values.map((cat) {
            final selected = store.filterCriteria.categories.contains(cat);
            return _CategoryChip(
              label: cat.displayName,
              selected: selected,
              onTap: () {
                if (selected) {
                  store.filterCriteria.categories.remove(cat);
                } else {
                  store.filterCriteria.categories.clear();
                  store.filterCriteria.categories.add(cat);
                }
                store.notifyFilterChanged();
              },
            );
          }),
        ],
      ),
    );
  }

  void _showFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const FilterScreen(),
    );
  }

  void _navigateToAdd(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddEditItemScreen()),
    );
  }

  void _navigateToDetail(BuildContext context, ClothingItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ItemDetailScreen(item: item),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _ClothingCard extends StatelessWidget {
  final ClothingItem item;
  final VoidCallback onTap;

  const _ClothingCard({required this.item, required this.onTap});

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
                    return Image.file(
                      File(snapshot.data!),
                      fit: BoxFit.cover,
                    );
                  }
                  return Container(
                    color: item.color.dartColor.withOpacity(0.15),
                    child: Center(
                      child: Icon(
                        item.category.icon,
                        size: 48,
                        color: item.color.dartColor,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: item.color.dartColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.name.isNotEmpty ? item.name : item.category.displayName,
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    children: [
                      _MiniTag(item.category.displayName),
                      _MiniTag(item.style.displayName),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String text;
  const _MiniTag(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}
