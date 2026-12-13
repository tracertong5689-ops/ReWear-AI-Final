/// 已保存的穿搭数据模型
class Outfit {
  const Outfit({
    required this.id,
    required this.name,
    required this.topId,
    required this.bottomId,
    required this.shoesId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String topId;
  final String bottomId;
  final String shoesId;
  final String createdAt;

  /// JSON 转 Outfit
  factory Outfit.fromJson(Map<String, dynamic> json) {
    return Outfit(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      topId: json['topId']?.toString() ?? '',
      bottomId: json['bottomId']?.toString() ?? '',
      shoesId: json['shoesId']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  /// Outfit 转 JSON，供 POST 使用
  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'topId': topId,
      'bottomId': bottomId,
      'shoesId': shoesId,
      'createdAt': createdAt,
    };
  }

  Outfit copyWith({
    String? id,
    String? name,
    String? topId,
    String? bottomId,
    String? shoesId,
    String? createdAt,
  }) {
    return Outfit(
      id: id ?? this.id,
      name: name ?? this.name,
      topId: topId ?? this.topId,
      bottomId: bottomId ?? this.bottomId,
      shoesId: shoesId ?? this.shoesId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
