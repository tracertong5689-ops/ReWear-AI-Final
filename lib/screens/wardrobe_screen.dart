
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
  String _searchQuery = '';

  final TextEditingController _searchController =
      TextEditingController();

  final List<Map<String, String>> _categories = [
    {'id': 'all', 'name': '전체'},
    {'id': 'top', 'name': '상의'},
    {'id': 'bottom', 'name': '하의'},
    {'id': 'outerwear', 'name': '아우터'},
    {'id': 'shoes', 'name': '신발'},
    {'id': 'bag', 'name': '가방'},
    {'id': 'accessory', 'name': '액세서리'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddScreen() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const ClothingFormScreen(),
      ),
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

  List<Clothing> _filterClothes(List<Clothing> clothes) {
    return clothes.where((item) {
      final matchesCategory = _selectedCategory == 'all' ||
          item.category == _selectedCategory;

      final query = _searchQuery.trim().toLowerCase();

      final matchesSearch = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.color.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.tags.any(
            (tag) => tag.toLowerCase().contains(query),
          );

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClothingViewModel>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'My Wardrobe',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF0E9E1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFFB77D76),
                  size: 17,
                ),
                const SizedBox(width: 6),
                Text(
                  '${vm.favoriteCount}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: Color(0xFF59483C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 页面标题
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
            child: Text(
              '나의 옷장',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: const Color(0xFF342D27),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(22, 7, 22, 0),
            child: Text(
              '오늘의 나를 완성하는 나만의 옷장',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                color: const Color(0xFF95877B),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 搜索框
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 47,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFDF9),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFFEAE1D7),
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF342D27),
                ),
                decoration: InputDecoration(
                  hintText: '옷 이름이나 색상으로 검색하기',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFB3A69B),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF95877B),
                    size: 21,
                  ),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                          ),
                        ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 13,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // 分类筛选
          SizedBox(
            height: 39,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected =
                    _selectedCategory == category['id'];

                return ChoiceChip(
                  label: Text(category['name']!),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category['id']!;
                    });
                  },
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: selected
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: selected
                        ? Colors.white
                        : const Color(0xFF796B60),
                  ),
                  backgroundColor: const Color(0xFFFFFDF9),
                  selectedColor: const Color(0xFF8C7059),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF8C7059)
                        : const Color(0xFFE8DED3),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 17),

          // 衣服列表
          Expanded(
            child: FutureBuilder<List<Clothing>>(
              future: vm.clothesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF8C7059),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_outlined,
                            size: 48,
                            color: Color(0xFFB3A69B),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            '옷장을 불러오지 못했어요.',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF59483C),
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            '서버 연결을 확인한 후 다시 시도해 주세요.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF95877B),
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: vm.load,
                            icon: const Icon(Icons.refresh),
                            label: const Text('다시 불러오기'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allClothes = snapshot.data ?? [];
                final clothes = _filterClothes(allClothes);

                if (allClothes.isEmpty) {
                  return _EmptyWardrobe(
                    onAdd: _openAddScreen,
                  );
                }

                if (clothes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: Color(0xFFB3A69B),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '검색 결과가 없어요.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF59483C),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '다른 이름이나 카테고리로 검색해 보세요.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF95877B),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: const Color(0xFF8C7059),
                  onRefresh: () async {
                    vm.load();
                    await vm.clothesFuture;
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;

                      final crossAxisCount = width >= 1050
                          ? 4
                          : width >= 700
                              ? 3
                              : 2;

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          18,
                          2,
                          18,
                          110,
                        ),
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 13,
                          mainAxisSpacing: 15,
                          childAspectRatio: 0.70,
                        ),
                        itemCount: clothes.length,
                        itemBuilder: (context, index) {
                          final clothing = clothes[index];

                          return ClothingCard(
                            clothing: clothing,
                            onTap: () => _openDetail(clothing),
                            onFavorite: () =>
                                vm.toggleFavorite(clothing.id),
                            isFavorite:
                                vm.isFavorite(clothing.id),
                          );
                        },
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
        backgroundColor: const Color(0xFF8C7059),
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          '옷 추가하기',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// 衣服商品卡片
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
    return Material(
      color: const Color(0xFFFFFDF9),
      borderRadius: BorderRadius.circular(19),
      clipBehavior: Clip.antiAlias,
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

                  // 收藏按钮
                  Positioned(
                    top: 9,
                    right: 9,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.94),
                      shape: const CircleBorder(),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 19,
                          color: isFavorite
                              ? const Color(0xFFB77D76)
                              : const Color(0xFF75675D),
                        ),
                        onPressed: onFavorite,
                      ),
                    ),
                  ),

                  // 分类标签
                  Positioned(
                    left: 9,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _categoryName(clothing.category),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF796B60),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF342D27),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _colorName(clothing.color),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF95877B),
                    ),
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

// 衣服详情页
class ClothingDetailScreen extends StatelessWidget {
  const ClothingDetailScreen({
    super.key,
    required this.clothing,
  });

  final Clothing clothing;

  Future<void> _edit(BuildContext context) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ClothingFormScreen(
          clothing: clothing,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ClothingViewModel>();
    final isFavorite = vm.isFavorite(clothing.id);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text('옷 상세 정보'),
        actions: [
          IconButton(
            tooltip: '즐겨찾기',
            onPressed: () => vm.toggleFavorite(clothing.id),
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite
                  ? const Color(0xFFB77D76)
                  : null,
            ),
          ),
          IconButton(
            tooltip: '수정',
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: 0.95,
              child: _ClothingImage(image: clothing.image),
            ),
          ),

          const SizedBox(height: 25),

          Text(
            clothing.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF342D27),
                ),
          ),

          const SizedBox(height: 9),

          Text(
            clothing.subtitle.isEmpty
                ? '등록된 설명이 없어요.'
                : clothing.subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF95877B),
              height: 1.6,
            ),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFDF9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFEAE1D7),
              ),
            ),
            child: Column(
              children: [
                _DetailRow(
                  label: '카테고리',
                  value: _categoryName(clothing.category),
                ),
                const Divider(
                  height: 22,
                  color: Color(0xFFEAE1D7),
                ),
                _DetailRow(
                  label: '색상',
                  value: clothing.color.isEmpty
                      ? '미입력'
                      : _colorName(clothing.color),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            '옷 태그',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF342D27),
            ),
          ),

          const SizedBox(height: 12),

          if (clothing.tags.isEmpty)
            const Text(
              '등록된 태그가 없어요.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF95877B),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: clothing.tags
                  .map(
                    (tag) => Chip(
                      label: Text(tag),
                      backgroundColor: const Color(0xFFF0E9E1),
                      side: BorderSide.none,
                      labelStyle: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF796B60),
                      ),
                    ),
                  )
                  .toList(),
            ),

          const SizedBox(height: 30),

          FilledButton.icon(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('옷 정보 수정하기'),
          ),
        ],
      ),
    );
  }
}

// 本地图片组件
class _ClothingImage extends StatelessWidget {
  const _ClothingImage({
    required this.image,
  });

  final String image;

  @override
  Widget build(BuildContext context) {
    Widget placeholder({bool error = false}) {
      return Container(
        color: const Color(0xFFF0E9E1),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              error
                  ? Icons.image_not_supported_outlined
                  : Icons.checkroom_outlined,
              size: 42,
              color: const Color(0xFFB3A69B),
            ),
            const SizedBox(height: 7),
            Text(
              error ? '이미지를 불러올 수 없어요' : '이미지 없음',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF95877B),
              ),
            ),
          ],
        ),
      );
    }

    if (image.trim().isEmpty) {
      return placeholder();
    }

    // 本地 assets 图片
    if (image.startsWith('assets/')) {
      return Image.asset(
        image,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) {
          return placeholder(error: true);
        },
      );
    }

    // 兼容旧数据中的网络图片地址
    return Image.network(
      image,
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (_, __, ___) {
        return placeholder(error: true);
      },
    );
  }
}

// 空衣橱页面
class _EmptyWardrobe extends StatelessWidget {
  const _EmptyWardrobe({
    required this.onAdd,
  });

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: Color(0xFFF0E9E1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.checkroom_outlined,
                size: 48,
                color: Color(0xFF8C7059),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              '아직 옷장이 비어 있어요',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF342D27),
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              '첫 번째 옷을 추가하고\n나만의 옷장을 만들어 보세요.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF95877B),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('첫 번째 옷 추가하기'),
            ),
          ],
        ),
      ),
    );
  }
}

// 详情信息行
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 85,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF95877B),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF342D27),
            ),
          ),
        ),
      ],
    );
  }
}

// 分类韩语名称
String _categoryName(String category) {
  switch (category) {
    case 'top':
      return '상의';
    case 'bottom':
      return '하의';
    case 'shoes':
      return '신발';
    case 'outerwear':
      return '아우터';
    case 'bag':
      return '가방';
    case 'accessory':
      return '액세서리';
    default:
      return '기타';
  }
}

// 颜色韩语名称
String _colorName(String color) {
  const colorNames = {
    'white': '화이트',
    'black': '블랙',
    'gray': '그레이',
    'grey': '그레이',
    'beige': '베이지',
    'brown': '브라운',
    'blue': '블루',
    'navy': '네이비',
    'red': '레드',
    'pink': '핑크',
    'green': '그린',
    'yellow': '옐로우',
    'cream': '크림',
    'purple': '퍼플',
    'silver': '실버',
    'gold': '골드',
  };

  return colorNames[color.toLowerCase()] ?? color;
}
