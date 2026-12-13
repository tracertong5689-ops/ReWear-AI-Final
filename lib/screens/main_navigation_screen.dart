
import 'package:flutter/material.dart';

import '../services/weather_service.dart';
import 'outfit_creator_screen.dart';
import 'today_my_page_screen.dart';
import 'wardrobe_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    this.weatherService,
  });

  final WeatherService? weatherService;

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  late final WeatherService _weatherService;
  late final bool _ownsWeatherService;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    // 正式运行时自己创建天气服务。
    // 测试时使用外部传入的 FakeWeatherService。
    _ownsWeatherService = widget.weatherService == null;
    _weatherService = widget.weatherService ?? WeatherService();

    _pages = [
      const WardrobeScreen(),
      const OutfitCreatorScreen(),
      TodayMyPageScreen(
        weatherService: _weatherService,
      ),
    ];
  }

  @override
  void dispose() {
    // 只释放由当前导航页面自己创建的服务。
    if (_ownsWeatherService) {
      _weatherService.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom),
            label: 'Wardrobe',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style),
            label: 'Outfit',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Today & Me',
          ),
        ],
      ),
    );
  }
}
