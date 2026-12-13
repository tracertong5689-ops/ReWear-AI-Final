/// 衣服数据模型
/// category: top / bottom / shoes / outerwear / accessory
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

  /// JSON 转 Clothing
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

  /// Clothing 转 JSON，供 POST / PATCH 使用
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

/// 衣服分类
const clothingCategories = ['top', 'bottom', 'shoes', 'outerwear', 'accessory'];
