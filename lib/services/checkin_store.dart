import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/daily_checkin.dart';
import 'image_store.dart';

class CheckInStore extends ChangeNotifier {
  List<DailyCheckIn> checkIns = [];

  File? _file;

  CheckInStore() {
    _init();
  }

  Future<void> _init() async {
    final dir = await getApplicationDocumentsDirectory();
    _file = File('${dir.path}/checkins.json');
    await load();
  }

  Future<void> load() async {
    if (_file == null || !await _file!.exists()) return;
    try {
      final content = await _file!.readAsString();
      if (content.isEmpty) return;
      final decoded = jsonDecode(content);
      if (decoded is! List) return;
      checkIns = decoded
          .map((e) => DailyCheckIn.fromJson(e as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('[CheckInStore] load error: $e');
    }
  }

  Future<void> save() async {
    if (_file == null) return;
    try {
      final jsonStr = DailyCheckIn.toJsonList(checkIns);
      await _file!.writeAsString(jsonStr);
    } catch (e) {
      debugPrint('[CheckInStore] save error: $e');
    }
  }

  Future<void> add(DailyCheckIn checkIn) async {
    checkIns.insert(0, checkIn);
    notifyListeners();
    await save();
  }

  Future<void> delete(DailyCheckIn checkIn) async {
    for (final path in checkIn.outfitImagePaths) {
      await ImageStore().deleteImage(path);
    }
    checkIns.removeWhere((e) => e.id == checkIn.id);
    notifyListeners();
    await save();
  }

  Future<void> update(DailyCheckIn checkIn) async {
    final idx = checkIns.indexWhere((e) => e.id == checkIn.id);
    if (idx >= 0) {
      checkIns[idx] = checkIn;
      notifyListeners();
      await save();
    }
  }

  DailyCheckIn? get todayCheckIn {
    final now = DateTime.now();
    for (final ci in checkIns) {
      if (ci.date.year == now.year &&
          ci.date.month == now.month &&
          ci.date.day == now.day) {
        return ci;
      }
    }
    return null;
  }

  List<DailyCheckIn> checkInsForDate(DateTime date) {
    return checkIns.where((ci) {
      return ci.date.year == date.year &&
          ci.date.month == date.month &&
          ci.date.day == date.day;
    }).toList();
  }

  /// 最近 N 天的打卡统计
  ({int count, double avgSatisfaction}) recentStats({int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final recent = checkIns.where((ci) => ci.date.isAfter(cutoff)).toList();
    if (recent.isEmpty) return (count: 0, avgSatisfaction: 0);
    final sum = recent.fold<int>(0, (acc, ci) => acc + ci.satisfaction.value);
    final avg = sum / recent.length;
    return (count: recent.length, avgSatisfaction: avg);
  }
}
