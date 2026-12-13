import 'package:flutter/foundation.dart';

import '../data/clothing_repository.dart';
import '../models/clothing.dart';

/// 衣橱共享状态：衣服列表、收藏状态和数据刷新。
class ClothingViewModel extends ChangeNotifier {
  ClothingViewModel(this._repository) {
    clothesFuture = _repository.fetchAll();
  }

  final ClothingRepository _repository;

  late Future<List<Clothing>> clothesFuture;

  final Set<String> _favoriteIds = {};

  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  /// 重新从服务器读取衣服。
  void load() {
    clothesFuture = _repository.fetchAll();
    notifyListeners();
  }

  /// 新增衣服：POST。
  Future<Clothing> addClothing(Clothing clothing) async {
    final saved = await _repository.create(clothing);
    load();
    return saved;
  }

  /// 修改衣服：PATCH。
  Future<Clothing> updateClothing(Clothing clothing) async {
    final saved = await _repository.update(clothing);
    load();
    return saved;
  }
}
