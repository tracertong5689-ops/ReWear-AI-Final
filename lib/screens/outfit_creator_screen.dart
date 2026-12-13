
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
      _showMessage('코디 이름을 입력해 주세요.');
      return;
    }

    if (_topId == null || _bottomId == null || _shoesId == null) {
      _showMessage('상의, 하의, 신발을 모두 선택해 주세요.');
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

      _showMessage('코디가 저장되었습니다.');
    } catch (e) {
      if (!mounted) return;
      _showMessage('저장에 실패했습니다. 다시 시도해 주세요.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '나만의 코디 만들기',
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
                  const Text('옷장 정보를 불러오지 못했습니다.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: clothingVm.load,
                    child: const Text('다시 불러오기'),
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '오늘은 어떤 스타일로 입을까요?',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '내 옷장에서 마음에 드는 아이템을 골라 나만의 코디를 완성해 보세요.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _SelectionSection(
                title: '01. 상의 선택',
                subtitle: '오늘 입고 싶은 상의를 골라주세요.',
                icon: Icons.checkroom_outlined,
                clothes: tops,
                selectedId: _topId,
                onChanged: (value) => setState(() => _topId = value),
              ),

              const SizedBox(height: 18),

              _SelectionSection(
                title: '02. 하의 선택',
                subtitle: '상의와 잘 어울리는 하의를 골라주세요.',
                icon: Icons.dry_cleaning_outlined,
                clothes: bottoms,
                selectedId: _bottomId,
                onChanged: (value) => setState(() => _bottomId = value),
              ),

              const SizedBox(height: 18),

              _SelectionSection(
                title: '03. 신발 선택',
                subtitle: '마지막으로 신발을 선택해 주세요.',
                icon: Icons.directions_walk_outlined,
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

              Text(
                '코디 이름',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '코디 이름을 입력해 주세요',
                  hintText: '예: 데일리 캠퍼스룩',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveOutfit,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.favorite_border),
                  label: Text(
                    _isSaving ? '저장 중...' : '내 코디 저장하기',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 36),

              Row(
                children: [
                  Text(
                    '저장한 코디',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    'MY LOOKBOOK',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.2,
                          color: colors.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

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
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text('저장한 코디를 불러오지 못했습니다.'),
                            TextButton(
                              onPressed: outfitVm.load,
                              child: const Text('다시 불러오기'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final outfits = outfitSnapshot.data ?? [];

                  if (outfits.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Icons.checkroom_outlined,
                              size: 36,
                              color: colors.secondary,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              '아직 저장한 코디가 없습니다.',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '첫 번째 코디를 만들어 보세요!',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: outfits.map((outfit) {
                      final top = _findClothing(clothes, outfit.topId);
                      final bottom = _findClothing(clothes, outfit.bottomId);
                      final shoe = _findClothing(clothes, outfit.shoesId);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              _SavedOutfitImage(clothing: top),
                              const SizedBox(width: 5),
                              _SavedOutfitImage(clothing: bottom),
                              const SizedBox(width: 5),
                              _SavedOutfitImage(clothing: shoe),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      outfit.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${top?.title ?? '상의'} · '
                                      '${bottom?.title ?? '하의'} · '
                                      '${shoe?.title ?? '신발'}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.favorite,
                                color: colors.primary,
                                size: 19,
                              ),
                            ],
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
    required this.subtitle,
    required this.icon,
    required this.clothes,
    required this.selectedId,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Clothing> clothes;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: colors.primary, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (clothes.isEmpty)
              const Text('등록된 아이템이 없습니다. 옷장에 먼저 추가해 주세요.')
            else
              DropdownButtonFormField<String>(
                initialValue: clothes.any((c) => c.id == selectedId)
                    ? selectedId
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(
                  hintText: '아이템을 선택해 주세요',
                  prefixIcon: Icon(Icons.checkroom_outlined),
                ),
                items: clothes.map((clothing) {
                  return DropdownMenuItem<String>(
                    value: clothing.id,
                    child: Text(
                      '${clothing.title} · ${_colorName(clothing.color)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            if (selectedId != null &&
                clothes.any((c) => c.id == selectedId)) ...[
              const SizedBox(height: 12),
              _SelectedClothingPreview(
                clothing: clothes.firstWhere((c) => c.id == selectedId),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SelectedClothingPreview extends StatelessWidget {
  const _SelectedClothingPreview({required this.clothing});

  final Clothing clothing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 76,
            height: 76,
            child: _ClothingAssetImage(image: clothing.image),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                clothing.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                _colorName(clothing.color),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const Icon(Icons.check_circle, color: Color(0xFF8C7059)),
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

  Widget _previewItem(
    BuildContext context,
    String label,
    Clothing? clothing,
  ) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 112,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: clothing == null
                ? const Icon(Icons.add, size: 30)
                : _ClothingAssetImage(image: clothing.image),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 3),
          Text(
            clothing?.title ?? '미선택',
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
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 19),
                const SizedBox(width: 8),
                Text(
                  '나의 코디 미리보기',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _previewItem(context, '상의', top),
                _previewItem(context, '하의', bottom),
                _previewItem(context, '신발', shoes),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedOutfitImage extends StatelessWidget {
  const _SavedOutfitImage({required this.clothing});

  final Clothing? clothing;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: SizedBox(
        width: 48,
        height: 58,
        child: clothing == null
            ? const Icon(Icons.checkroom_outlined)
            : _ClothingAssetImage(image: clothing!.image),
      ),
    );
  }
}

class _ClothingAssetImage extends StatelessWidget {
  const _ClothingAssetImage({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    final path = image.trim();

    if (path.isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.checkroom_outlined),
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Icon(Icons.broken_image_outlined),
        );
      },
    );
  }
}

String _colorName(String color) {
  switch (color.toLowerCase()) {
    case 'white':
      return '화이트';
    case 'black':
      return '블랙';
    case 'blue':
      return '블루';
    case 'beige':
      return '베이지';
    case 'brown':
      return '브라운';
    case 'cream':
      return '크림';
    case 'silver':
      return '실버';
    case 'gold':
      return '골드';
    case 'gray':
    case 'grey':
      return '그레이';
    default:
      return color;
  }
}
