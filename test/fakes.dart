import 'package:final_starter/data/clothing_repository.dart';
import 'package:final_starter/data/outfit_repository.dart';
import 'package:final_starter/data/place_repository.dart';

import 'package:final_starter/models/clothing.dart';
import 'package:final_starter/models/outfit.dart';
import 'package:final_starter/models/place.dart';

import 'package:final_starter/services/weather_service.dart';

/// =======================================================
/// 1. Fake Place Repository
/// 旧项目地点功能测试使用，暂时保留。
/// =======================================================

class FakePlaceRepository implements PlaceRepository {
  FakePlaceRepository({List<Place>? seed, this.fail = false})
    : places = [...?seed];

  final List<Place> places;
  final bool fail;
  final List<Place> created = [];

  int _nextId = 100;

  @override
  Future<List<Place>> fetchAll() async {
    if (fail) {
      throw Exception('模拟地点服务器错误');
    }

    return List.of(places);
  }

  @override
  Future<Place> create(Place draft) async {
    if (fail) {
      throw Exception('模拟地点服务器错误');
    }

    final saved = Place(
      id: '${_nextId++}',
      title: draft.title,
      category: draft.category,
      memo: draft.memo,
      rating: draft.rating,
    );

    places.add(saved);
    created.add(saved);

    return saved;
  }

  @override
  Future<Place> update(Place place) async {
    if (fail) {
      throw Exception('模拟地点服务器错误');
    }

    final index = places.indexWhere((item) => item.id == place.id);

    if (index == -1) {
      throw Exception('找不到需要修改的地点');
    }

    places[index] = place;

    return place;
  }
}

const samplePlaces = [
  Place(id: '1', title: '중앙도서관 3층', category: '공부', rating: 5),
  Place(id: '2', title: '정문 앞 카페', category: '카페', rating: 4),
];

/// =======================================================
/// 2. Fake Clothing Repository
/// 模拟衣橱数据，不连接 json-server。
/// =======================================================

class FakeClothingRepository implements ClothingRepository {
  FakeClothingRepository({List<Clothing>? seed, this.fail = false})
    : clothes = [...?seed];

  final List<Clothing> clothes;
  final bool fail;

  final List<Clothing> created = [];
  final List<Clothing> updated = [];
  final List<String> deleted = [];

  int _nextId = 100;

  @override
  Future<List<Clothing>> fetchAll() async {
    if (fail) {
      throw Exception('模拟衣橱服务器错误');
    }

    return List.of(clothes);
  }

  @override
  Future<Clothing> create(Clothing clothing) async {
    if (fail) {
      throw Exception('模拟添加衣服失败');
    }

    final saved = clothing.copyWith(
      id: clothing.id.isEmpty ? '${_nextId++}' : clothing.id,
    );

    clothes.add(saved);
    created.add(saved);

    return saved;
  }

  @override
  Future<Clothing> update(Clothing clothing) async {
    if (fail) {
      throw Exception('模拟修改衣服失败');
    }

    final index = clothes.indexWhere((item) => item.id == clothing.id);

    if (index == -1) {
      throw Exception('找不到需要修改的衣服');
    }

    clothes[index] = clothing;
    updated.add(clothing);

    return clothing;
  }

  @override
  Future<void> delete(String id) async {
    if (fail) {
      throw Exception('模拟删除衣服失败');
    }

    final index = clothes.indexWhere((item) => item.id == id);

    if (index == -1) {
      throw Exception('找不到需要删除的衣服');
    }

    clothes.removeAt(index);
    deleted.add(id);
  }
}

/// 测试用衣服数据
const sampleClothes = [
  Clothing(
    id: '1',
    title: 'White T-shirt',
    category: 'top',
    color: 'white',
    image: '',
  ),
  Clothing(
    id: '2',
    title: 'Blue Jeans',
    category: 'bottom',
    color: 'blue',
    image: '',
  ),
  Clothing(
    id: '3',
    title: 'White Sneakers',
    category: 'shoes',
    color: 'white',
    image: '',
  ),
];

/// =======================================================
/// 3. Fake Outfit Repository
/// 模拟已保存穿搭数据，不连接 json-server。
/// =======================================================

class FakeOutfitRepository implements OutfitRepository {
  FakeOutfitRepository({List<Outfit>? seed, this.fail = false})
    : outfits = [...?seed];

  final List<Outfit> outfits;
  final bool fail;

  final List<Outfit> created = [];

  int _nextId = 100;

  @override
  Future<List<Outfit>> fetchAll() async {
    if (fail) {
      throw Exception('模拟穿搭服务器错误');
    }

    return List.of(outfits);
  }

  @override
  Future<Outfit> create(Outfit outfit) async {
    if (fail) {
      throw Exception('模拟保存穿搭失败');
    }

    final saved = outfit.copyWith(
      id: outfit.id.isEmpty ? '${_nextId++}' : outfit.id,
    );

    outfits.add(saved);
    created.add(saved);

    return saved;
  }
}

/// 测试用穿搭数据
const sampleOutfits = [
  Outfit(
    id: '1',
    name: 'Daily Casual',
    topId: '1',
    bottomId: '2',
    shoesId: '3',
    createdAt: '2026-12-13',
  ),
];

/// =======================================================
/// 4. Fake Weather Service
/// 模拟 Open-Meteo 天气 API，不访问真实网络。
/// =======================================================

class FakeWeatherService extends WeatherService {
  FakeWeatherService({this.shouldFail = false});

  final bool shouldFail;

  int fetchCount = 0;

  @override
  Future<Map<String, dynamic>> fetchWeather() async {
    fetchCount++;

    if (shouldFail) {
      throw Exception('模拟天气服务错误');
    }

    return {
      'temperature_2m': 12.0,
      'apparent_temperature': 10.0,
      'relative_humidity_2m': 65,
      'wind_speed_10m': 8.0,
      'weather_code': 2,
    };
  }
}
