import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/clothing_item.dart';
import '../services/wardrobe_store.dart';
import '../services/image_store.dart';
import 'add_edit_item_screen.dart';
import 'outfit_match_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  final ClothingItem item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.name.isNotEmpty ? item.name : '衣物详情'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 大图
            _buildImage(context),
            // 属性列表
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAttrGrid(context),
                  if (item.seasons.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildSectionTitle(context, '适用季节'),
                    Wrap(
                      spacing: 8,
                      children: item.seasons
                          .map((s) => Chip(
                                avatar: Icon(s.icon, size: 16),
                                label: Text(s.displayName),
                              ))
                          .toList(),
                    ),
                  ],
                  if (item.scenes.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildSectionTitle(context, '出行场景'),
                    Wrap(
                      spacing: 8,
                      children: item.scenes
                          .map((s) => Chip(
                                avatar: Icon(s.icon, size: 16),
                                label: Text(s.displayName),
                              ))
                          .toList(),
                    ),
                  ],
                  if (item.note.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildSectionTitle(context, '备注'),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(item.note),
                    ),
                  ],
                  const SizedBox(height: 20),
                  // 搭配入口
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                OutfitMatchScreen(selectedItem: item),
                          ),
                        );
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('为这件衣服生成搭配方案'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddEditItemScreen(editingItem: item),
          ),
        ),
        child: const Icon(Icons.edit),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.2,
      child: FutureBuilder<String?>(
        future: ImageStore().imagePath(item.imagePath),
        builder: (context, snapshot) {
          if (item.imagePath != null && snapshot.hasData && snapshot.data != null) {
            return Image.file(
              File(snapshot.data!),
              fit: BoxFit.cover,
              width: double.infinity,
            );
          }
          return Container(
            color: item.color.dartColor.withOpacity(0.15),
            child: Center(
              child: Icon(
                item.category.icon,
                size: 80,
                color: item.color.dartColor,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildAttrGrid(BuildContext context) {
    final attrs = <(_AttrData, dynamic)>[
      (_AttrData('类别', Icons.checkroom), item.category.displayName),
      (_AttrData('色系', Icons.palette), item.color.displayName),
      (_AttrData('风格', Icons.brush), item.style.displayName),
      (_AttrData('厚度', Icons.layers), item.thickness.displayName),
      (_AttrData('面料', Icons.texture), item.fabric.isNotEmpty ? item.fabric : '未填写'),
      (_AttrData('频率', Icons.bar_chart), item.frequency.displayName),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.1,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: attrs.length,
      itemBuilder: (context, index) {
        final (data, value) = attrs[index];
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(data.icon, size: 20, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 4),
              Text(data.label, style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 2),
              Text(
                value.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除确认'),
        content: Text('确定要删除「${item.name}」吗？关联的图片也会被删除。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<WardrobeStore>().delete(item);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _AttrData {
  final String label;
  final IconData icon;
  const _AttrData(this.label, this.icon);
}
