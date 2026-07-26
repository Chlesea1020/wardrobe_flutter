import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/clothing_item.dart';
import '../models/enums.dart';
import '../models/outfit_recommendation.dart';
import 'image_store.dart';

class WardrobeStore extends ChangeNotifier {
  List<ClothingItem> items = [];
  OutfitFilterCriteria filterCriteria = OutfitFilterCriteria();

  File? _file;

  /// 公共方法：更新筛选条件并通知监听者
  void applyFilter(OutfitFilterCriteria criteria) {
    filterCriteria = criteria;
    notifyListeners();
  }

  /// 公共方法：通知筛选条件已变更
  void notifyFilterChanged() {
    notifyListeners();
  }

  WardrobeStore() {
    _init();
  }

  Future<void> _init() async {
    final dir = await getApplicationDocumentsDirectory();
    _file = File('${dir.path}/wardrobe_items.json');
    await load();
  }

  Future<void> load() async {
    if (_file == null || !await _file!.exists()) return;
    try {
      final content = await _file!.readAsString();
      final list = content.isNotEmpty
          ? (jsonDecodeList(content))
          : <ClothingItem>[];
      items = list;
      notifyListeners();
    } catch (e) {
      debugPrint('[WardrobeStore] load error: $e');
    }
  }

  static List<ClothingItem> jsonDecodeList(String content) {
    if (content.isEmpty) return [];
    final decoded = jsonDecode(content);
    if (decoded is! List) return [];
    return decoded
        .map((e) => ClothingItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save() async {
    if (_file == null) return;
    try {
      final jsonStr = ClothingItem.toJsonList(items);
      await _file!.writeAsString(jsonStr);
    } catch (e) {
      debugPrint('[WardrobeStore] save error: $e');
    }
  }

  // MARK: - CRUD

  Future<void> add(ClothingItem item) async {
    items.insert(0, item);
    notifyListeners();
    await save();
  }

  Future<void> update(ClothingItem item) async {
    final idx = items.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      items[idx] = item;
      notifyListeners();
      await save();
    }
  }

  Future<void> delete(ClothingItem item) async {
    if (item.imagePath != null) {
      ImageStore().deleteImage(item.imagePath!);
    }
    items.removeWhere((e) => e.id == item.id);
    notifyListeners();
    await save();
  }

  // MARK: - Query

  ClothingItem? itemById(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<ClothingItem> get filteredItems {
    return items.where((item) {
      final c = filterCriteria;
      if (c.colors.isNotEmpty && !c.colors.contains(item.color)) return false;
      if (c.styles.isNotEmpty && !c.styles.contains(item.style)) return false;
      if (c.seasons.isNotEmpty &&
          c.seasons.intersection(item.seasons.toSet()).isEmpty) return false;
      if (c.categories.isNotEmpty &&
          !c.categories.contains(item.category)) return false;
      if (c.scenes.isNotEmpty &&
          c.scenes.intersection(item.scenes.toSet()).isEmpty) return false;
      if (c.searchText.isNotEmpty) {
        final keyword = c.searchText.toLowerCase();
        final matchName = item.name.toLowerCase().contains(keyword);
        final matchFabric = item.fabric.toLowerCase().contains(keyword);
        final matchNote = item.note.toLowerCase().contains(keyword);
        if (!matchName && !matchFabric && !matchNote) return false;
      }
      return true;
    }).toList();
  }

  List<ClothingItem> itemsInCategory(ClothingCategory? category) {
    if (category == null) return items;
    return items.where((e) => e.category == category).toList();
  }

  Map<ClothingCategory, int> get countByCategory {
    final map = <ClothingCategory, int>{};
    for (final item in items) {
      map[item.category] = (map[item.category] ?? 0) + 1;
    }
    return map;
  }

  int get totalCount => items.length;
}
