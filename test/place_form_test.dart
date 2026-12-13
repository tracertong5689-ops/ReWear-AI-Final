
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  group('ReWear AI：衣橱 Repository 测试', () {
    test('可以读取衣橱中的衣服', () async {
      final repository = FakeClothingRepository(
        seed: sampleClothes,
      );

      final clothes = await repository.fetchAll();

      expect(clothes.length, 3);
      expect(clothes.any((item) => item.title == 'White T-shirt'), true);
      expect(clothes.any((item) => item.title == 'Blue Jeans'), true);
    });

    test('可以添加一件新衣服', () async {
      final repository = FakeClothingRepository();

      final created = await repository.create(
        sampleClothes.first.copyWith(id: ''),
      );

      expect(created.id, isNotEmpty);
      expect(repository.created.length, 1);
      expect(repository.clothes.length, 1);
    });

    test('可以修改已有衣服', () async {
      final repository = FakeClothingRepository(
        seed: sampleClothes,
      );

      final updated = sampleClothes.first.copyWith(
        color: 'black',
      );

      await repository.update(updated);

      expect(repository.updated.length, 1);
      expect(repository.clothes.first.color, 'black');
    });
  });

  group('ReWear AI：穿搭 Repository 测试', () {
    test('可以读取已经保存的穿搭', () async {
      final repository = FakeOutfitRepository(
        seed: sampleOutfits,
      );

      final outfits = await repository.fetchAll();

      expect(outfits.length, 1);
      expect(outfits.first.name, 'Daily Casual');
    });

    test('可以保存一套新穿搭', () async {
      final repository = FakeOutfitRepository();

      final created = await repository.create(
        sampleOutfits.first.copyWith(id: ''),
      );

      expect(created.id, isNotEmpty);
      expect(repository.created.length, 1);
      expect(repository.outfits.length, 1);
    });
  });
}
