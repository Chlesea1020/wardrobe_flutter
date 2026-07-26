import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ImageStore {
  static final ImageStore _instance = ImageStore._internal();
  factory ImageStore() => _instance;
  ImageStore._internal();

  Directory? _imagesDir;

  Future<Directory> _getImagesDir() async {
    if (_imagesDir != null) return _imagesDir!;
    final docs = await getApplicationDocumentsDirectory();
    _imagesDir = Directory('${docs.path}/clothing_images');
    if (!_imagesDir!.existsSync()) {
      await _imagesDir!.create(recursive: true);
    }
    return _imagesDir!;
  }

  /// 保存图片字节到本地，返回文件名
  Future<String?> saveImage(Uint8List bytes) async {
    try {
      final dir = await _getImagesDir();
      final fileName = 'img_${const Uuid().v4()}.jpg';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);
      return fileName;
    } catch (e) {
      debugPrint('[ImageStore] save error: $e');
      return null;
    }
  }

  /// 根据文件名加载图片文件
  Future<File?> loadImage(String? path) async {
    if (path == null) return null;
    try {
      final dir = await _getImagesDir();
      final file = File('${dir.path}/$path');
      if (await file.exists()) return file;
      return null;
    } catch (e) {
      debugPrint('[ImageStore] load error: $e');
      return null;
    }
  }

  /// 同步获取图片路径 (用于 Image.file)
  Future<String?> imagePath(String? path) async {
    if (path == null) return null;
    final dir = await _getImagesDir();
    return '${dir.path}/$path';
  }

  /// 删除本地图片
  Future<void> deleteImage(String path) async {
    try {
      final dir = await _getImagesDir();
      final file = File('${dir.path}/$path');
      if (await file.exists()) await file.delete();
    } catch (e) {
      debugPrint('[ImageStore] delete error: $e');
    }
  }
}
