
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../viewmodels/clothing_view_model.dart';
import '../viewmodels/outfit_view_model.dart';
import '../services/weather_service.dart';

class TodayMyPageScreen extends StatefulWidget {
  const TodayMyPageScreen({
    super.key,
    this.weatherService,
  });

  // 允许测试时传入 Fake WeatherService。
  // 正式运行时不传入，默认使用真实天气服务。
  final WeatherService? weatherService;

  @override
  State<TodayMyPageScreen> createState() => _TodayMyPageScreenState();
}

class _TodayMyPageScreenState extends State<TodayMyPageScreen> {
  late final WeatherService _weatherService;
  late final bool _ownsWeatherService;
  late Future<Map<String, dynamic>> _weatherFuture;

  @override
  void initState() {
    super.initState();

    _ownsWeatherService = widget.weatherService == null;
    _weatherService = widget.weatherService ?? WeatherService();

    _weatherFuture = _weatherService.fetchWeather();
  }

  @override
  void dispose() {
    // 只有页面自己创建的服务才由页面负责释放。
    // 外部注入的服务由创建它的一方管理。
    if (_ownsWeatherService) {
      _weatherService.dispose();
    }

    super.dispose();
  }

  void _reloadWeather() {
    setState(() {
      _weatherFuture = _weatherService.fetchWeather();
    });
  }

  String _weatherDescription(int code) {
    if (code == 0) return '晴朗';
    if (code == 1 || code == 2) return '大致晴朗';
    if (code == 3) return '多云';
    if (code == 45 || code == 48) return '有雾';
    if (code >= 51 && code <= 57) return '毛毛雨';
    if (code >= 61 && code <= 67) return '下雨';
    if (code >= 71 && code <= 77) return '下雪';
    if (code >= 80 && code <= 82) return '阵雨';
    if (code >= 85 && code <= 86) return '阵雪';
    if (code >= 95) return '雷雨';

    return '天气信息';
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_outlined;

    if (code == 1 || code == 2 || code == 3) {
      return Icons.cloud_outlined;
    }

    if (code == 45 || code == 48) {
      return Icons.foggy;
    }

    if (code >= 71 && code <= 86) {
      return Icons.ac_unit;
    }

    if (code >= 95) {
      return Icons.thunderstorm_outlined;
    }

    if (code >= 51 && code <= 82) {
      return Icons.water_drop_outlined;
    }

    return Icons.cloud_outlined;
  }

  String _todayDate() {
    final now = DateTime.now();

    return '${now.year}年${now.month}月${now.day}日';
  }

  String _recommendation(int? temperature, List<Clothing> clothes) {
    if (clothes.isEmpty) {
      return '先在 My Wardrobe 添加衣服，就可以获得穿搭建议。';
    }

    if (temperature == null) {
      return '可以从衣橱中选择舒适、适合日常活动的衣服。';
    }

    if (temperature <= 5) {
      return '天气较冷，建议选择保暖上衣和外套，注意防寒。';
    }

    if (temperature <= 15) {
      return '天气偏凉，建议采用长袖上衣搭配长裤。';
    }

    if (temperature <= 25) {
      return '气温比较舒适，可以选择日常休闲风格。';
    }

    return '天气较热，建议选择轻薄、透气的衣服。';
  }

  Clothing? _findByCategory(
    List<Clothing> clothes,
    String category,
  ) {
    for (final clothing in clothes) {
      if (clothing.category == category) {
        return clothing;
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final clothingVm = context.watch<ClothingViewModel>();
    final outfitVm = context.watch<OutfitViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Today & My Page',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<Clothing>>(
        future: clothingVm.clothesFuture,
        builder: (context, clothingSnapshot) {
          if (clothingSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (clothingSnapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  const Text('衣橱数据加载失败。'),
                  TextButton(
                    onPressed: clothingVm.load,
                    child: const Text('重新加载'),
                  ),
                ],
              ),
            );
          }

          final clothes = clothingSnapshot.data ?? [];

          final top = _findByCategory(clothes, 'top');
          final bottom = _findByCategory(clothes, 'bottom');
          final shoes = _findByCategory(clothes, 'shoes');

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Today',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                _todayDate(),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 18),

              // 天气信息
              FutureBuilder<Map<String, dynamic>>(
                future: _weatherFuture,
                builder: (context, weatherSnapshot) {
                  if (weatherSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }

                  if (weatherSnapshot.hasError ||
                      !weatherSnapshot.hasData) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.cloud_off_outlined,
                              size: 36,
                            ),
                            const SizedBox(height: 8),
                            const Text('暂时无法获取天气信息'),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _reloadWeather,
                              icon: const Icon(Icons.refresh),
                              label: const Text('重新获取'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final weather = weatherSnapshot.data!;

                  final temperature =
                      (weather['temperature_2m'] as num?)?.round();

                  final feelsLike =
                      (weather['apparent_temperature'] as num?)?.round();

                  final humidity =
                      (weather['relative_humidity_2m'] as num?)?.round();

                  final windSpeed =
                      (weather['wind_speed_10m'] as num?)?.round();

                  final code =
                      (weather['weather_code'] as num?)?.toInt() ?? 0;

                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            Theme.of(context)
                                .colorScheme
                                .surfaceContainerHigh,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 18,
                              ),
                              SizedBox(width: 5),
                              Text('Seoul, South Korea'),
                              Spacer(),
                              Text('LIVE WEATHER'),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Icon(
                                _weatherIcon(code),
                                size: 58,
                              ),
                              const SizedBox(width: 18),
                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    temperature == null
                                        ? '--°'
                                        : '$temperature°C',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  Text(_weatherDescription(code)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          const Divider(),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              _WeatherMetric(
                                icon: Icons.thermostat,
                                label: '体感温度',
                                value: feelsLike == null
                                    ? '--'
                                    : '$feelsLike°C',
                              ),
                              _WeatherMetric(
                                icon: Icons.water_drop_outlined,
                                label: '湿度',
                                value: humidity == null
                                    ? '--'
                                    : '$humidity%',
                              ),
                              _WeatherMetric(
                                icon: Icons.air,
                                label: '风速',
                                value: windSpeed == null
                                    ? '--'
                                    : '$windSpeed km/h',
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: _reloadWeather,
                              icon: const Icon(
                                Icons.refresh,
                                size: 16,
                              ),
                              label: const Text('刷新天气'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // 每日穿搭建议
              Text(
                'Daily Outfit',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),

              FutureBuilder<Map<String, dynamic>>(
                future: _weatherFuture,
                builder: (context, weatherSnapshot) {
                  int? temperature;

                  if (weatherSnapshot.hasData) {
                    temperature =
                        (weatherSnapshot.data!['temperature_2m']
                                as num?)
                            ?.round();
                  }

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.auto_awesome),
                              SizedBox(width: 8),
                              Text(
                                'AI 穿搭建议',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Spacer(),
                              Chip(
                                label: Text('Mock AI'),
                                visualDensity:
                                    VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _recommendation(temperature, clothes),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _SuggestedItem(
                                label: '上衣',
                                clothing: top,
                              ),
                              _SuggestedItem(
                                label: '下装',
                                clothing: bottom,
                              ),
                              _SuggestedItem(
                                label: '鞋子',
                                clothing: shoes,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '此建议由本地规则生成，用于功能演示，并非真实 AI 模型结果。',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // 个人主页统计
              Text(
                'My Page',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),

              FutureBuilder(
                future: outfitVm.outfitsFuture,
                builder: (context, outfitSnapshot) {
                  final outfitCount =
                      outfitSnapshot.data?.length ?? 0;

                  return GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    children: [
                      _StatCard(
                        icon: Icons.checkroom_outlined,
                        label: '衣服总数',
                        value: '${clothes.length}',
                      ),
                      _StatCard(
                        icon: Icons.favorite_border,
                        label: '收藏数量',
                        value: '${clothingVm.favoriteCount}',
                      ),
                      _StatCard(
                        icon: Icons.style_outlined,
                        label: '穿搭数量',
                        value: outfitSnapshot.hasError
                            ? '--'
                            : '$outfitCount',
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.checkroom_outlined),
                  ),
                  title: const Text('ReWear AI'),
                  subtitle: const Text(
                    'Your wardrobe, your style.',
                  ),
                  trailing: const Icon(
                    Icons.favorite,
                    color: Colors.pink,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// 天气数据展示组件
class _WeatherMetric extends StatelessWidget {
  const _WeatherMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

// 穿搭推荐衣服展示组件
class _SuggestedItem extends StatelessWidget {
  const _SuggestedItem({
    required this.label,
    required this.clothing,
  });

  final String label;
  final Clothing? clothing;

  @override
  Widget build(BuildContext context) {
    final item = clothing;

    return Expanded(
      child: Column(
        children: [
          Container(
            height: 68,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: item == null
                ? const Icon(Icons.add)
                : item.image.trim().isEmpty
                    ? const Icon(
                        Icons.checkroom_outlined,
                      )
                    : ClipRRect(
                        borderRadius:
                            BorderRadius.circular(10),
                        child: Image.network(
                          item.image,
                          fit: BoxFit.cover,
                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return const Icon(
                              Icons.checkroom_outlined,
                            );
                          },
                        ),
                      ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          Text(
            item?.title ?? '未选择',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// 个人主页统计卡片
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 6,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
