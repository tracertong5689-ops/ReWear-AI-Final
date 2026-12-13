import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/clothing.dart';

/// 衣服数据的唯一访问入口。
abstract class ClothingRepository {
  Future<List<Clothing>> fetchAll();

  Future<Clothing> create(Clothing clothing);

  Future<Clothing> update(Clothing clothing);

  Future<void> delete(String id);
}

/// 通过 json-server 读取和保存衣服。
class HttpClothingRepository implements ClothingRepository {
  HttpClothingRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Uri get _clothesUri => Uri.parse('$apiBase/clothes');

  @override
  Future<List<Clothing>> fetchAll() async {
    final response = await _client
        .get(_clothesUri)
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      throw Exception('衣服列表加载失败：HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));

    if (decoded is! List) {
      throw const FormatException('服务器返回的衣服数据格式不正确');
    }

    return decoded
        .map((item) => Clothing.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Clothing> create(Clothing clothing) async {
    final response = await _client
        .post(
          _clothesUri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(clothing.toJson()),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('添加衣服失败：HTTP ${response.statusCode}');
    }

    return Clothing.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  @override
  Future<Clothing> update(Clothing clothing) async {
    final uri = Uri.parse(
      '$apiBase/clothes/${Uri.encodeComponent(clothing.id)}',
    );

    final response = await _client
        .patch(
          uri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(clothing.toJson()),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      throw Exception('修改衣服失败：HTTP ${response.statusCode}');
    }

    return Clothing.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> delete(String id) async {
    final uri = Uri.parse('$apiBase/clothes/${Uri.encodeComponent(id)}');

    final response = await _client
        .delete(uri)
        .timeout(const Duration(seconds: 5));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('删除衣服失败：HTTP ${response.statusCode}');
    }
  }
}
