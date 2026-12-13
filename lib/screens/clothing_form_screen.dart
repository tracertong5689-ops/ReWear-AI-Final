import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../viewmodels/clothing_view_model.dart';
import '../widgets/rewear_dark_pattern_demo.dart';
import '../widgets/clothing_image.dart';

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

  final List<Map<String, String>> _imageOptions = [
    {'name': '화이트 반팔 티셔츠', 'path': 'assets/images/clothes/white_tshirt.png'},
    {'name': '블루 스트레이트 데님', 'path': 'assets/images/clothes/blue_jeans.png'},
    {'name': '화이트 스니커즈', 'path': 'assets/images/clothes/white_sneakers.png'},
    {'name': '화이트 미니스커트', 'path': 'assets/images/clothes/white_skirt.png'},
    {'name': '베이지 니트', 'path': 'assets/images/clothes/beige_knit.png'},
    {'name': '블랙 가디건', 'path': 'assets/images/clothes/black_cardigan.png'},
    {
      'name': '블루 스트라이프 셔츠',
      'path': 'assets/images/clothes/blue_striped_shirt.png',
    },
    {'name': '크림 블라우스', 'path': 'assets/images/clothes/cream_blouse.png'},
    {'name': '블랙 슬랙스', 'path': 'assets/images/clothes/black_trousers.png'},
    {'name': '데님 스커트', 'path': 'assets/images/clothes/denim_skirt.png'},
    {'name': '베이지 와이드 팬츠', 'path': 'assets/images/clothes/beige_pants.png'},
    {'name': '베이지 트렌치코트', 'path': 'assets/images/clothes/beige_trench.png'},
    {'name': '블랙 재킷', 'path': 'assets/images/clothes/black_blazer.png'},
    {'name': '브라운 재킷', 'path': 'assets/images/clothes/brown_jacket.png'},
    {'name': '블랙 로퍼', 'path': 'assets/images/clothes/black_loafers.png'},
    {'name': '베이지 플랫슈즈', 'path': 'assets/images/clothes/beige_flats.png'},
    {'name': '브라운 숄더백', 'path': 'assets/images/clothes/brown_shoulder_bag.png'},
    {'name': '블랙 핸드백', 'path': 'assets/images/clothes/black_handbag.png'},
    {'name': '골드 목걸이', 'path': 'assets/images/clothes/gold_necklace.png'},
    {'name': '실버 귀걸이', 'path': 'assets/images/clothes/silver_earrings.png'},
  ];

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

    _imageController.addListener(_onImageChanged);
  }

  void _onImageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _imageController.removeListener(_onImageChanged);
    _titleController.dispose();
    _subtitleController.dispose();
    _colorController.dispose();
    _tagsController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  void _selectImage(String? path) {
    if (path == null) return;

    _imageController.text = path;
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile == null) return;

      final originalBytes = await pickedFile.readAsBytes();
      final decodedImage = img.decodeImage(originalBytes);

      if (decodedImage == null) {
        throw Exception('이미지를 읽을 수 없습니다.');
      }

      final resizedImage = img.copyResize(
        decodedImage,
        width: decodedImage.width >= decodedImage.height ? 1000 : null,
        height: decodedImage.height > decodedImage.width ? 1000 : null,
      );

      final compressedBytes = img.encodeJpg(resizedImage, quality: 75);

      final base64Image = base64Encode(compressedBytes);

      if (!mounted) return;

      _imageController.text = 'data:image/jpeg;base64,$base64Image';

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('사진을 선택했어요.')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사진을 불러오지 못했어요. 다시 시도해 주세요.')),
      );
    }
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
        SnackBar(
          content: Text(widget.isEditing ? '옷 정보가 수정되었어요.' : '새로운 옷이 추가되었어요.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('저장에 실패했어요. 다시 시도해 주세요.')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '필수 입력 항목이에요.';
    }
    return null;
  }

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

  Widget _buildSectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF342D27),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Color(0xFF95877B)),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    Widget emptyPreview() {
      return const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 43,
            color: Color(0xFFB3A69B),
          ),
          SizedBox(height: 9),
          Text(
            '이미지를 선택해 주세요.',
            style: TextStyle(fontSize: 12, color: Color(0xFF95877B)),
          ),
        ],
      );
    }

    Widget errorPreview() {
      return const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 42,
            color: Color(0xFFB3A69B),
          ),
          SizedBox(height: 8),
          Text(
            '이미지를 불러올 수 없어요.',
            style: TextStyle(fontSize: 12, color: Color(0xFF95877B)),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      height: 230,
      decoration: BoxDecoration(
        color: const Color(0xFFF0E9E1),
        borderRadius: BorderRadius.circular(19),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClothingImage(
        image: _imageController.text.trim(),
        fit: BoxFit.contain,
        placeholder: emptyPreview(),
        errorWidget: errorPreview(),
      ),
    );
  }

  Widget _buildImageSelector() {
    final currentImage = _imageController.text.trim();

    final selectedOption =
        _imageOptions.any((item) => item['path'] == currentImage)
        ? currentImage
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('옷 이미지', '직접 사진을 업로드하거나 준비된 이미지를 선택할 수 있어요.'),

        _buildImagePreview(),

        const SizedBox(height: 14),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('내 사진에서 선택하기'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ),

        const SizedBox(height: 13),

        DropdownButtonFormField<String>(
          value: selectedOption,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: '또는 예시 이미지 선택',
            prefixIcon: Icon(Icons.photo_library_outlined),
          ),
          hint: const Text('준비된 이미지를 선택해 주세요'),
          items: _imageOptions.map((item) {
            return DropdownMenuItem<String>(
              value: item['path'],
              child: Text(item['name']!, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: _selectImage,
        ),

        const SizedBox(height: 13),

        TextFormField(
          controller: _imageController,
          decoration: const InputDecoration(
            labelText: '이미지 경로 또는 URL',
            hintText: 'assets/images/clothes/...',
            prefixIcon: Icon(Icons.link_rounded),
          ),
          keyboardType: TextInputType.url,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: Text(
          widget.isEditing ? '옷 정보 수정' : '새 옷 추가',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 35),
          children: [
            Text(
              widget.isEditing ? '옷 정보를 수정해 보세요.' : '새로운 옷을 옷장에 추가해 보세요.',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: Color(0xFF342D27),
                letterSpacing: -0.7,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              '나만의 스타일을 기록하고 관리할 수 있어요.',
              style: TextStyle(fontSize: 13, color: Color(0xFF95877B)),
            ),

            const SizedBox(height: 28),

            _buildImageSelector(),

            const SizedBox(height: 30),

            _buildSectionTitle('기본 정보', '옷의 이름과 기본 정보를 입력해 주세요.'),

            _buildTextField(
              controller: _titleController,
              label: '옷 이름 *',
              hint: '예: 화이트 기본 티셔츠',
              icon: Icons.checkroom_outlined,
              validator: _requiredValidator,
            ),

            const SizedBox(height: 17),

            _buildTextField(
              controller: _subtitleController,
              label: '옷 설명',
              hint: '예: 데일리 코튼 반팔 티셔츠',
              icon: Icons.description_outlined,
            ),

            const SizedBox(height: 17),

            DropdownButtonFormField<String>(
              value: _category,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: '카테고리 *',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: clothingCategories.map((category) {
                return DropdownMenuItem<String>(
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

            const SizedBox(height: 30),

            _buildSectionTitle('스타일 정보', '색상과 태그를 입력해 옷을 더 쉽게 관리해 보세요.'),

            _buildTextField(
              controller: _colorController,
              label: '색상 *',
              hint: '예: white, black, beige',
              icon: Icons.palette_outlined,
              validator: _requiredValidator,
            ),

            const SizedBox(height: 17),

            TextFormField(
              controller: _tagsController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: '스타일 태그',
                hintText: '예: 데일리, 캐주얼, 미니멀',
                helperText: '여러 태그는 쉼표(,)로 구분해 주세요.',
                prefixIcon: Icon(Icons.sell_outlined),
              ),
            ),

            const SizedBox(height: 20),

            const RewearDarkPatternDemo(),

            const SizedBox(height: 24),

            SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveClothing,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(
                  _isSaving
                      ? '저장 중...'
                      : widget.isEditing
                      ? '수정 완료'
                      : '옷장에 추가하기',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            const Center(
              child: Text(
                '나만의 옷장을 예쁘게 채워 보세요.',
                style: TextStyle(fontSize: 11, color: Color(0xFF95877B)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
