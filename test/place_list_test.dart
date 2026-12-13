
import 'package:final_starter/data/memory_place_repository.dart';
import 'package:final_starter/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  testWidgets('ReWear AI：三个底部导航都可以显示和切换', (tester) async {
    final weather = FakeWeatherService();

    await tester.pumpWidget(
      AppRoot(
        repository: MemoryPlaceRepository(),
        clothingRepository: FakeClothingRepository(
          seed: sampleClothes,
        ),
        outfitRepository: FakeOutfitRepository(
          seed: sampleOutfits,
        ),
        weatherService: weather,
      ),
    );

    await tester.pumpAndSettle();

    // 检查三个导航入口
    expect(find.text('Wardrobe'), findsOneWidget);
    expect(find.text('Outfit'), findsOneWidget);
    expect(find.text('Today & Me'), findsOneWidget);

    // 切换到穿搭页面
    await tester.tap(find.text('Outfit'));
    await tester.pumpAndSettle();

    // 切换到 Today & Me 页面
    await tester.tap(find.text('Today & Me'));
    await tester.pumpAndSettle();

    // 天气服务已被调用，说明 Fake 注入成功
    expect(weather.fetchCount, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    weather.dispose();
  });

  testWidgets('ReWear AI：可以正常启动并显示衣橱导航', (tester) async {
    final weather = FakeWeatherService();

    await tester.pumpWidget(
      AppRoot(
        repository: MemoryPlaceRepository(),
        clothingRepository: FakeClothingRepository(
          seed: sampleClothes,
        ),
        outfitRepository: FakeOutfitRepository(
          seed: sampleOutfits,
        ),
        weatherService: weather,
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Wardrobe'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    weather.dispose();
  });
}
