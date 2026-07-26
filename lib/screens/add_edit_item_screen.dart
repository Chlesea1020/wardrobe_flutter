import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/clothing_item.dart';
import '../models/enums.dart';
import '../services/wardrobe_store.dart';
import '../services/image_store.dart';
import '../widgets/chip_selector.dart';

class AddEditItemScreen extends StatefulWidget {
  final ClothingItem? editingItem;

  const AddEditItemScreen({super.key, this.editingItem});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  late TextEditingController _nameController;
  late TextEditingController _fabricController;
  late TextEditingController _noteController;

  late ClothingCategory _category;
  late ColorTheme _color;
  late ClothingStyle _style;
  late WearFrequency _frequency;
  late ClothingThickness _thickness;
  late Set<Season> _seasons;
  late Set<OutingScene> _scenes;
  String? _imagePath;
  bool _isSaving = false;

  bool get _isEditing => widget.editingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.editingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _fabricController = TextEditingController(text: item?.fabric ?? '');
    _noteController = TextEditingController(text: item?.note ?? '');
    _category = item?.category ?? ClothingCategory.top;
    _color = item?.color ?? ColorTheme.black;
    _style = item?.style ?? ClothingStyle.casual;
    _frequency = item?.frequency ?? WearFrequency.occasional;
    _thickness = item?.thickness ?? ClothingThickness.medium;
    _seasons = Set.from(item?.seasons ?? []);
    _scenes = Set.from(item?.scenes ?? []);
    _imagePath = item?.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fabricController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑衣物' : '添加衣物'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: const Text('保存'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 图片选择区
            _buildImagePicker(),
            const SizedBox(height: 20),

            // 名称
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '单品名称',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label_outline),
              ),
            ),
            const SizedBox(height: 16),

            // 衣物大类 (单选)
            Text('衣物大类', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ClothingCategory.values.map((cat) {
                return ChoiceChip(
                  label: Text(cat.displayName),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 主色系 (单选)
            Text('主色系', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ColorTheme.values.map((color) {
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: color.dartColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black12,
                            width: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(color.displayName),
                    ],
                  ),
                  selected: _color == color,
                  onSelected: (_) => setState(() => _color = color),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 细分风格 (单选)
            Text('细分风格', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ClothingStyle.values.map((style) {
                return ChoiceChip(
                  label: Text(style.displayName),
                  selected: _style == style,
                  onSelected: (_) => setState(() => _style = style),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 厚度 (单选)
            Text('衣物厚度', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ClothingThickness.values.map((thick) {
                return ChoiceChip(
                  label: Text(thick.displayName),
                  selected: _thickness == thick,
                  onSelected: (_) => setState(() => _thickness = thick),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 适用季节 (多选)
            ChipSelector<Season>(
              title: '适用季节',
              options: Season.values,
              selected: _seasons,
              labelBuilder: (s) => s.displayName,
              iconBuilder: (s) => s.icon,
              onChanged: (set) => setState(() => _seasons = set),
            ),
            const SizedBox(height: 16),

            // 出行场景 (多选)
            ChipSelector<OutingScene>(
              title: '出行场景',
              options: OutingScene.values,
              selected: _scenes,
              labelBuilder: (s) => s.displayName,
              iconBuilder: (s) => s.icon,
              onChanged: (set) => setState(() => _scenes = set),
            ),
            const SizedBox(height: 16),

            // 面料
            TextField(
              controller: _fabricController,
              decoration: const InputDecoration(
                labelText: '面料材质',
                hintText: '如：棉、聚酯纤维、羊毛等',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.texture),
              ),
            ),
            const SizedBox(height: 16),

            // 穿着频率 (单选)
            Text('穿着频率', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: WearFrequency.values.map((freq) {
                return ChoiceChip(
                  label: Text(freq.displayName),
                  selected: _frequency == freq,
                  onSelected: (_) => setState(() => _frequency = freq),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 备注
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '备注',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: GestureDetector(
        onTap: _pickImage,
        child: Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 1,
              style: BorderStyle.solid,
            ),
          ),
          child: _imagePath != null
              ? FutureBuilder<String?>(
                  future: ImageStore().imagePath(_imagePath),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(snapshot.data!),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 200,
                        ),
                      );
                    }
                    return _buildPlaceholder();
                  },
                )
              : _buildPlaceholder(),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo,
          size: 48,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: 8),
        Text(
          '点击上传衣物照片',
          style: TextStyle(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('拍照'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('从相册选择'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final xFile = await picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 70,
      );
      if (xFile == null) return;

      final bytes = await xFile.readAsBytes();
      final savedPath = await ImageStore().saveImage(Uint8List.fromList(bytes));
      if (savedPath != null) {
        setState(() => _imagePath = savedPath);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('图片选择失败: $e')),
        );
      }
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入单品名称')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final store = context.read<WardrobeStore>();
    final item = ClothingItem(
      id: widget.editingItem?.id,
      name: name,
      category: _category,
      color: _color,
      style: _style,
      seasons: _seasons.toList(),
      fabric: _fabricController.text.trim(),
      frequency: _frequency,
      scenes: _scenes.toList(),
      thickness: _thickness,
      imagePath: _imagePath,
      note: _noteController.text.trim(),
      createdAt: widget.editingItem?.createdAt,
    );

    if (_isEditing) {
      await store.update(item);
    } else {
      await store.add(item);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}
