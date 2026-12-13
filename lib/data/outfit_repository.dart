import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/outfit.dart';

/// 已保存穿搭的数据访问入口。
abstract class OutfitRepository {
  Future<List<Outfit>> fetchAll();

  Future<Outfit> create(Outfit outfit);
}

/// 通过 json-server 读取和保存穿搭。
class HttpOutfitRepository implements OutfitRepository {
  HttpOutfitRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Uri get _outfitsUri => Uri.parse('$apiBase/outfits');

  @override
  Future<List<Outfit>> fetchAll() async {
    final response = await _client
        .get(_outfitsUri)
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      throw Exception('穿搭列表加载失败：HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));

    if (decoded is! List) {
      throw const FormatException('服务器返回的穿搭数据格式不正确');
    }

    return decoded
        .map((item) => Outfit.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Outfit> create(Outfit outfit) async {
    final response = await _client
        .post(
          _outfitsUri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(outfit.toJson()),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('保存穿搭失败：HTTP ${response.statusCode}');
    }

    return Outfit.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }
}
