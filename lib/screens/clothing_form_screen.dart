import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../viewmodels/clothing_view_model.dart';

class ClothingFormScreen extends StatefulWidget {
  const ClothingFormScreen({super.key, this.clothing});

  final Clothing? clothing;

  bool get isEditing => clothing != null;

  @override
  State<ClothingFormScreen> createState() => _ClothingFormScreenState();
}

class _ClothingFormScreenState extends State<ClothingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _colorController;
  late final TextEditingController _tagsController;
  late final TextEditingController _imageController;

  late String _category;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final clothing = widget.clothing;

    _titleController = TextEditingController(text: clothing?.title ?? '');
    _subtitleController = TextEditingController(text: clothing?.subtitle ?? '');
    _colorController = TextEditingController(text: clothing?.color ?? '');
    _tagsController = TextEditingController(
      text: clothing?.tags.join(', ') ?? '',
    );
    _imageController = TextEditingController(text: clothing?.image ?? '');

    _category = clothing?.category ?? 'top';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _colorController.dispose();
    _tagsController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _saveClothing() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final clothing = Clothing(
      id: widget.clothing?.id ?? '',
      title: _titleController.text.trim(),
      subtitle: _subtitleController.text.trim(),
      image: _imageController.text.trim(),
      tags: _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList(),
      category: _category,
      color: _colorController.text.trim(),
    );

    try {
      final vm = context.read<ClothingViewModel>();

      if (widget.isEditing) {
        await vm.updateClothing(clothing);
      } else {
        await vm.addClothing(clothing);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isEditing ? '衣服修改成功！' : '衣服添加成功！')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('保存失败：$e')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '此项为必填内容';
    }
    return null;
  }

  String _categoryName(String category) {
    switch (category) {
      case 'top':
        return '上衣';
      case 'bottom':
        return '下装';
      case 'shoes':
        return '鞋子';
      case 'outerwear':
        return '外套';
      case 'accessory':
        return '配饰';
      default:
        return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? '编辑衣服' : '添加衣服')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.isEditing ? '修改衣服信息' : '添加一件新衣服',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '填写衣服的基本信息，保存后会自动更新你的衣橱。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '衣服名称 *',
                hintText: '例如：White T-shirt',
                prefixIcon: Icon(Icons.checkroom),
                border: OutlineInputBorder(),
              ),
              validator: _requiredValidator,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _subtitleController,
              decoration: const InputDecoration(
                labelText: '衣服描述',
                hintText: '例如：Basic cotton T-shirt',
                prefixIcon: Icon(Icons.description_outlined),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: '衣服分类 *',
                prefixIcon: Icon(Icons.category_outlined),
                border: OutlineInputBorder(),
              ),
              items: clothingCategories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(_categoryName(category)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(
                labelText: '颜色 *',
                hintText: '例如：white、black、blue',
                prefixIcon: Icon(Icons.palette_outlined),
                border: OutlineInputBorder(),
              ),
              validator: _requiredValidator,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: '标签',
                hintText: '例如：basic, casual, daily',
                helperText: '多个标签请用英文逗号隔开',
                prefixIcon: Icon(Icons.sell_outlined),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _imageController,
              decoration: const InputDecoration(
                labelText: '衣服图片网址',
                hintText: 'https://example.com/image.jpg',
                helperText: '可以暂时留空',
                prefixIcon: Icon(Icons.image_outlined),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 28),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveClothing,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? '保存中...' : '保存'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
