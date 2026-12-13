import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../viewmodels/clothing_view_model.dart';
import 'clothing_form_screen.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  String _selectedCategory = 'all';

  final List<Map<String, String>> _categories = [
    {'id': 'all', 'name': '全部'},
    {'id': 'top', 'name': '上衣'},
    {'id': 'bottom', 'name': '下装'},
    {'id': 'shoes', 'name': '鞋子'},
    {'id': 'outerwear', 'name': '外套'},
    {'id': 'accessory', 'name': '配饰'},
  ];

  Future<void> _openAddScreen() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ClothingFormScreen()),
    );
  }

  Future<void> _openDetail(Clothing clothing) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ClothingDetailScreen(clothing: clothing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClothingViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Wardrobe',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Row(
                children: [
                  const Icon(Icons.favorite, color: Colors.pink, size: 19),
                  const SizedBox(width: 5),
                  Text('${vm.favoriteCount}'),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text(
              '我的衣橱',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '整理你的衣服，发现更多穿搭可能。',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 18),

          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected = _selectedCategory == category['id'];

                return ChoiceChip(
                  label: Text(category['name']!),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category['id']!;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: FutureBuilder<List<Clothing>>(
              future: vm.clothesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off_outlined, size: 48),
                          const SizedBox(height: 12),
                          const Text('衣橱加载失败，请检查服务器连接。'),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: vm.load,
                            icon: const Icon(Icons.refresh),
                            label: const Text('重新加载'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allClothes = snapshot.data ?? [];

                final clothes = _selectedCategory == 'all'
                    ? allClothes
                    : allClothes
                          .where((item) => item.category == _selectedCategory)
                          .toList();

                if (allClothes.isEmpty) {
                  return _EmptyWardrobe(onAdd: _openAddScreen);
                }

                if (clothes.isEmpty) {
                  return const Center(child: Text('这个分类暂时没有衣服。'));
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    vm.load();
                    await vm.clothesFuture;
                  },
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    physics: const AlwaysScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: clothes.length,
                    itemBuilder: (context, index) {
                      final clothing = clothes[index];

                      return ClothingCard(
                        clothing: clothing,
                        onTap: () => _openDetail(clothing),
                        onFavorite: () => vm.toggleFavorite(clothing.id),
                        isFavorite: vm.isFavorite(clothing.id),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddScreen,
        icon: const Icon(Icons.add),
        label: const Text('添加衣服'),
      ),
    );
  }
}

class ClothingCard extends StatelessWidget {
  const ClothingCard({
    super.key,
    required this.clothing,
    required this.onTap,
    required this.onFavorite,
    required this.isFavorite,
  });

  final Clothing clothing;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ClothingImage(image: clothing.image),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: const CircleBorder(),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.pink : Colors.black87,
                        ),
                        onPressed: onFavorite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_categoryName(clothing.category)} · ${clothing.color}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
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

class ClothingDetailScreen extends StatelessWidget {
  const ClothingDetailScreen({super.key, required this.clothing});

  final Clothing clothing;

  Future<void> _edit(BuildContext context) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ClothingFormScreen(clothing: clothing)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClothingViewModel>();
    final isFavorite = vm.isFavorite(clothing.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('衣服详情'),
        actions: [
          IconButton(
            tooltip: '收藏',
            onPressed: () => vm.toggleFavorite(clothing.id),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.pink : null,
            ),
          ),
          IconButton(
            tooltip: '编辑',
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 1,
              child: _ClothingImage(image: clothing.image),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            clothing.title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            clothing.subtitle.isEmpty ? '暂无描述' : clothing.subtitle,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          _DetailRow(label: '分类', value: _categoryName(clothing.category)),
          _DetailRow(
            label: '颜色',
            value: clothing.color.isEmpty ? '未填写' : clothing.color,
          ),
          const SizedBox(height: 16),
          Text(
            '衣服标签',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (clothing.tags.isEmpty)
            const Text('暂无标签')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: clothing.tags
                  .map((tag) => Chip(label: Text(tag)))
                  .toList(),
            ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('编辑衣服信息'),
          ),
        ],
      ),
    );
  }
}

class _ClothingImage extends StatelessWidget {
  const _ClothingImage({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    if (image.trim().isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(
          Icons.checkroom_outlined,
          size: 58,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Image.network(
      image,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image_outlined, size: 48),
        );
      },
    );
  }
}

class _EmptyWardrobe extends StatelessWidget {
  const _EmptyWardrobe({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.checkroom_outlined, size: 64),
            const SizedBox(height: 16),
            const Text(
              '你的衣橱还是空的',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('添加第一件衣服，开始整理你的衣橱吧。'),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('添加衣服'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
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
      return '其他';
  }
}
