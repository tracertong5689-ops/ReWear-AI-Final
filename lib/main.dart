
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'data/clothing_repository.dart';
import 'data/memory_place_repository.dart';
import 'data/outfit_repository.dart';
import 'data/place_repository.dart';
import 'screens/main_navigation_screen.dart';
import 'services/weather_service.dart';
import 'viewmodels/clothing_view_model.dart';
import 'viewmodels/outfit_view_model.dart';
import 'viewmodels/place_view_model.dart';
import 'viewmodels/settings_view_model.dart';

void main() {
  final PlaceRepository repository = demoMode
      ? MemoryPlaceRepository()
      : HttpPlaceRepository();

  final ClothingRepository clothingRepository =
      HttpClothingRepository();

  final OutfitRepository outfitRepository =
      HttpOutfitRepository();

  runApp(
    AppRoot(
      repository: repository,
      clothingRepository: clothingRepository,
      outfitRepository: outfitRepository,
    ),
  );
}

class AppRoot extends StatelessWidget {
  const AppRoot({
    super.key,
    required this.repository,
    this.clothingRepository,
    this.outfitRepository,
    this.weatherService,
    this.demoState,
  });

  final PlaceRepository repository;
  final ClothingRepository? clothingRepository;
  final OutfitRepository? outfitRepository;
  final WeatherService? weatherService;
  final DemoState? demoState;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PlaceViewModel(
            repository,
            demoState: demoState,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => ClothingViewModel(
            clothingRepository ?? HttpClothingRepository(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => OutfitViewModel(
            outfitRepository ?? HttpOutfitRepository(),
          ),
        ),
      ],
      child: FinalStarterApp(
        weatherService: weatherService,
      ),
    );
  }
}

class AppRoutes {
  static const home = '/';
  static const screen4 = '/screen4';
  static const screen5 = '/screen5';
}

class FinalStarterApp extends StatelessWidget {
  const FinalStarterApp({
    super.key,
    this.weatherService,
  });

  final WeatherService? weatherService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReWear AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => MainNavigationScreen(
          weatherService: weatherService,
        ),
        AppRoutes.screen4: (_) => MainNavigationScreen(
          weatherService: weatherService,
        ),
        AppRoutes.screen5: (_) => MainNavigationScreen(
          weatherService: weatherService,
        ),
      },
    );
  }
}
