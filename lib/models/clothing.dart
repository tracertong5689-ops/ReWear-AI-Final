
/// 의류 데이터 모델
/// category: top / bottom / shoes / outerwear / bag / accessory

class Clothing {
  const Clothing({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.image = '',
    this.tags = const [],
    required this.category,
    this.color = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String image;
  final List<String> tags;
  final String category;
  final String color;

  factory Clothing.fromJson(Map<String, dynamic> json) {
    return Clothing(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((tag) => tag.toString())
          .toList(),
      category: json['category']?.toString() ?? 'top',
      color: json['color']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'title': title,
      'subtitle': subtitle,
      'image': image,
      'tags': tags,
      'category': category,
      'color': color,
    };
  }

  Clothing copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? image,
    List<String>? tags,
    String? category,
    String? color,
  }) {
    return Clothing(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      image: image ?? this.image,
      tags: tags ?? this.tags,
      category: category ?? this.category,
      color: color ?? this.color,
    );
  }
}

/// 옷장 카테고리
const clothingCategories = [
  'top',
  'bottom',
  'shoes',
  'outerwear',
  'bag',
  'accessory',
];

/// 카테고리 한국어 이름
String clothingCategoryName(String category) {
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
