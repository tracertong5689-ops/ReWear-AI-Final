
import 'package:flutter/foundation.dart';

import '../config.dart';
import '../data/clothing_repository.dart';
import '../models/clothing.dart';

/// 衣橱共享状态：衣服列表、收藏状态和数据刷新。
class ClothingViewModel extends ChangeNotifier {
  ClothingViewModel(this._repository) {
    clothesFuture = _createInitialFuture();
  }

  final ClothingRepository _repository;

  late Future<List<Clothing>> clothesFuture;

  final Set<String> _favoriteIds = {};

  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  /// 根据 DEMO_STATE 创建初始数据加载状态。
  ///
  /// normal  : 正常读取服务器数据
  /// loading : 延迟读取，方便截取加载状态
  /// error   : 模拟加载失败
  /// empty   : 模拟服务器返回空列表
  Future<List<Clothing>> _createInitialFuture() async {
    switch (demoStateFromDefine) {
      case 'loading':
      case 'slow':
        await Future.delayed(const Duration(seconds: 15));
        return _repository.fetchAll();

      case 'error':
        throw Exception('Demo mode: clothing data loading failed.');

      case 'empty':
        return <Clothing>[];

      case 'normal':
      default:
        return _repository.fetchAll();
    }
  }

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

  /// 删除衣服：DELETE。
  Future<void> deleteClothing(String id) async {
    await _repository.delete(id);

    _favoriteIds.remove(id);

    load();
  }
}
