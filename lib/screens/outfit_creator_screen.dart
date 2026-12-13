import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../models/outfit.dart';
import '../viewmodels/clothing_view_model.dart';
import '../viewmodels/outfit_view_model.dart';

class OutfitCreatorScreen extends StatefulWidget {
  const OutfitCreatorScreen({super.key});

  @override
  State<OutfitCreatorScreen> createState() => _OutfitCreatorScreenState();
}

class _OutfitCreatorScreenState extends State<OutfitCreatorScreen> {
  final _nameController = TextEditingController();

  String? _topId;
  String? _bottomId;
  String? _shoesId;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveOutfit() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showMessage('请先填写穿搭名称。');
      return;
    }

    if (_topId == null || _bottomId == null || _shoesId == null) {
      _showMessage('请分别选择上衣、下装和鞋子。');
      return;
    }

    setState(() => _isSaving = true);

    final outfit = Outfit(
      id: '',
      name: name,
      topId: _topId!,
      bottomId: _bottomId!,
      shoesId: _shoesId!,
      createdAt: DateTime.now().toIso8601String(),
    );

    try {
      await context.read<OutfitViewModel>().addOutfit(outfit);

      if (!mounted) return;

      _nameController.clear();
      setState(() {
        _topId = null;
        _bottomId = null;
        _shoesId = null;
      });

      _showMessage('穿搭保存成功！');
    } catch (e) {
      if (!mounted) return;
      _showMessage('保存失败：$e');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Clothing? _findClothing(List<Clothing> clothes, String? id) {
    if (id == null) return null;

    for (final clothing in clothes) {
      if (clothing.id == id) return clothing;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final clothingVm = context.watch<ClothingViewModel>();
    final outfitVm = context.watch<OutfitViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Outfit Creator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Clothing>>(
        future: clothingVm.clothesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 48),
                  const SizedBox(height: 12),
                  const Text('衣服加载失败，请检查服务器连接。'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: clothingVm.load,
                    child: const Text('重新加载'),
                  ),
                ],
              ),
            );
          }

          final clothes = snapshot.data ?? [];

          final tops = clothes.where((c) => c.category == 'top').toList();
          final bottoms = clothes.where((c) => c.category == 'bottom').toList();
          final shoes = clothes.where((c) => c.category == 'shoes').toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Create Your Outfit',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '从你的衣橱中选择单品，搭配属于自己的穿搭。',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              _SelectionSection(
                title: '1. 选择上衣',
                icon: Icons.checkroom_outlined,
                clothes: tops,
                selectedId: _topId,
                onChanged: (value) => setState(() => _topId = value),
              ),
              const SizedBox(height: 16),

              _SelectionSection(
                title: '2. 选择下装',
                icon: Icons.dry_cleaning_outlined,
                clothes: bottoms,
                selectedId: _bottomId,
                onChanged: (value) => setState(() => _bottomId = value),
              ),
              const SizedBox(height: 16),

              _SelectionSection(
                title: '3. 选择鞋子',
                icon: Icons.directions_walk,
                clothes: shoes,
                selectedId: _shoesId,
                onChanged: (value) => setState(() => _shoesId = value),
              ),
              const SizedBox(height: 24),

              _OutfitPreview(
                top: _findClothing(clothes, _topId),
                bottom: _findClothing(clothes, _bottomId),
                shoes: _findClothing(clothes, _shoesId),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '穿搭名称',
                  hintText: '例如：Daily Casual Look',
                  prefixIcon: Icon(Icons.edit_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveOutfit,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? '保存中...' : '保存这套穿搭'),
                ),
              ),

              const SizedBox(height: 32),
              Text(
                'My Saved Outfits',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              FutureBuilder<List<Outfit>>(
                future: outfitVm.outfitsFuture,
                builder: (context, outfitSnapshot) {
                  if (outfitSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (outfitSnapshot.hasError) {
                    return Column(
                      children: [
                        const Text('穿搭列表加载失败。'),
                        TextButton(
                          onPressed: outfitVm.load,
                          child: const Text('重新加载'),
                        ),
                      ],
                    );
                  }

                  final outfits = outfitSnapshot.data ?? [];

                  if (outfits.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: Text('还没有保存的穿搭，创建你的第一套吧！')),
                      ),
                    );
                  }

                  return Column(
                    children: outfits.map((outfit) {
                      final top = _findClothing(clothes, outfit.topId);
                      final bottom = _findClothing(clothes, outfit.bottomId);
                      final shoe = _findClothing(clothes, outfit.shoesId);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.style_outlined),
                          ),
                          title: Text(outfit.name),
                          subtitle: Text(
                            '${top?.title ?? '上衣'} + '
                            '${bottom?.title ?? '下装'} + '
                            '${shoe?.title ?? '鞋子'}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SelectionSection extends StatelessWidget {
  const _SelectionSection({
    required this.title,
    required this.icon,
    required this.clothes,
    required this.selectedId,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final List<Clothing> clothes;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 10),
        if (clothes.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('这个分类还没有衣服，请先去衣橱添加。'),
            ),
          )
        else
          DropdownButtonFormField<String>(
            initialValue: clothes.any((c) => c.id == selectedId)
                ? selectedId
                : null,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            hint: const Text('请选择'),
            items: clothes.map((clothing) {
              return DropdownMenuItem<String>(
                value: clothing.id,
                child: Text(
                  '${clothing.title} (${clothing.color})',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
      ],
    );
  }
}

class _OutfitPreview extends StatelessWidget {
  const _OutfitPreview({
    required this.top,
    required this.bottom,
    required this.shoes,
  });

  final Clothing? top;
  final Clothing? bottom;
  final Clothing? shoes;

  Widget _previewItem(BuildContext context, String label, Clothing? clothing) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 92,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: clothing == null
                ? const Icon(Icons.add, size: 30)
                : clothing.image.trim().isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      clothing.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.checkroom_outlined),
                    ),
                  )
                : const Icon(Icons.checkroom_outlined, size: 34),
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 3),
          Text(
            clothing?.title ?? '未选择',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('穿搭预览', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Row(
              children: [
                _previewItem(context, '上衣', top),
                _previewItem(context, '下装', bottom),
                _previewItem(context, '鞋子', shoes),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
