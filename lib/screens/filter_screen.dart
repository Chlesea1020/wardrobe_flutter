import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../models/outfit_recommendation.dart';
import '../services/wardrobe_store.dart';
import '../widgets/chip_selector.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late OutfitFilterCriteria _criteria;

  @override
  void initState() {
    super.initState();
    _criteria = context.read<WardrobeStore>().filterCriteria.copy();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 1,
        minChildSize: 0.5,
        maxChildSize: 1,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // 顶部拖拽条
                Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _criteria = OutfitFilterCriteria();
                        });
                      },
                      child: const Text('重置'),
                    ),
                    Text('筛选', style: Theme.of(context).textTheme.titleMedium),
                    TextButton(
                      onPressed: _apply,
                      child: const Text('完成'),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      ChipSelector<ColorTheme>(
                        title: '色系',
                        options: ColorTheme.values,
                        selected: _criteria.colors,
                        labelBuilder: (c) => c.displayName,
                        colorBuilder: (c) => c.dartColor,
                        onChanged: (set) => setState(() => _criteria.colors = set),
                      ),
                      const SizedBox(height: 16),
                      ChipSelector<ClothingStyle>(
                        title: '穿搭风格',
                        options: ClothingStyle.values,
                        selected: _criteria.styles,
                        labelBuilder: (s) => s.displayName,
                        iconBuilder: (s) => s.icon,
                        onChanged: (set) => setState(() => _criteria.styles = set),
                      ),
                      const SizedBox(height: 16),
                      ChipSelector<Season>(
                        title: '季节',
                        options: Season.values,
                        selected: _criteria.seasons,
                        labelBuilder: (s) => s.displayName,
                        iconBuilder: (s) => s.icon,
                        onChanged: (set) => setState(() => _criteria.seasons = set),
                      ),
                      const SizedBox(height: 16),
                      ChipSelector<OutingScene>(
                        title: '出行场景',
                        options: OutingScene.values,
                        selected: _criteria.scenes,
                        labelBuilder: (s) => s.displayName,
                        iconBuilder: (s) => s.icon,
                        onChanged: (set) => setState(() => _criteria.scenes = set),
                      ),
                      const SizedBox(height: 16),
                      ChipSelector<ClothingCategory>(
                        title: '衣物类别',
                        options: ClothingCategory.values,
                        selected: _criteria.categories,
                        labelBuilder: (c) => c.displayName,
                        iconBuilder: (c) => c.icon,
                        onChanged: (set) => setState(() => _criteria.categories = set),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _apply() {
    final store = context.read<WardrobeStore>();
    store.applyFilter(_criteria);
    Navigator.pop(context);
  }
}
