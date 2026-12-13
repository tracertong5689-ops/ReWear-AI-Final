
import 'package:final_starter/data/memory_place_repository.dart';
import 'package:final_starter/models/place.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('메모리 Repository: 읽기 → 추가(POST) → 수정(PATCH)', () async {
    final repo = MemoryPlaceRepository();

    // GET：初始读取 4 条数据
    final first = await repo.fetchAll();
    expect(first.length, 4);

    // POST：添加新地点
    final created = await repo.create(
      const Place(
        id: '',
        title: '신촌 산책길',
        category: '산책',
        rating: 4,
      ),
    );

    expect(created.id, isNotEmpty);
    expect((await repo.fetchAll()).length, 5);

    // PATCH：修改刚刚添加的地点
    await repo.update(created.copyWith(rating: 2));

    final after = await repo.fetchAll();
    expect(
      after.firstWhere((place) => place.id == created.id).rating,
      2,
    );
  });
}
