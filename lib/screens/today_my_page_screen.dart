import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../viewmodels/clothing_view_model.dart';
import '../viewmodels/outfit_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../services/weather_service.dart';

class TodayMyPageScreen extends StatefulWidget {
  const TodayMyPageScreen({super.key, this.weatherService});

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

  String _todayDate() {
    final now = DateTime.now();

    const weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];

    return '${now.year}년 ${now.month}월 ${now.day}일 '
        '${weekdays[now.weekday - 1]}';
  }

  String _weatherDescription(int code) {
    if (code == 0) return '맑음';
    if (code == 1) return '대체로 맑음';
    if (code == 2) return '구름 조금';
    if (code == 3) return '흐림';
    if (code == 45 || code == 48) return '안개';
    if (code >= 51 && code <= 57) return '이슬비';
    if (code >= 61 && code <= 67) return '비';
    if (code >= 71 && code <= 77) return '눈';
    if (code >= 80 && code <= 82) return '소나기';
    if (code >= 85 && code <= 86) return '눈 소나기';
    if (code >= 95) return '천둥번개';

    return '날씨 정보';
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;

    if (code >= 1 && code <= 3) {
      return Icons.cloud_rounded;
    }

    if (code == 45 || code == 48) {
      return Icons.foggy;
    }

    if (code >= 71 && code <= 86) {
      return Icons.ac_unit_rounded;
    }

    if (code >= 95) {
      return Icons.thunderstorm_rounded;
    }

    if (code >= 51 && code <= 82) {
      return Icons.water_drop_rounded;
    }

    return Icons.cloud_outlined;
  }

  String _recommendation(int? temperature, List<Clothing> clothes) {
    if (clothes.isEmpty) {
      return '먼저 나의 옷장에 옷을 추가해 보세요. '
          '등록한 옷을 바탕으로 코디를 추천해 드릴게요.';
    }

    if (temperature == null) {
      return '오늘은 편안하고 활동하기 좋은 옷을 선택해 보세요.';
    }

    if (temperature <= 5) {
      return '오늘은 추운 날씨예요. 따뜻한 니트와 아우터를 '
          '함께 매치해 보세요.';
    }

    if (temperature <= 15) {
      return '조금 쌀쌀한 날씨예요. 긴팔 상의와 긴바지, '
          '가벼운 아우터를 추천해요.';
    }

    if (temperature <= 25) {
      return '활동하기 좋은 날씨예요. 편안한 데일리룩으로 '
          '산뜻하게 코디해 보세요.';
    }

    return '오늘은 더운 날씨예요. 가볍고 통기성이 좋은 '
        '옷으로 시원하게 코디해 보세요.';
  }

  Clothing? _findByCategory(List<Clothing> clothes, String category) {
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
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        title: const Text(
          'ReWear AI',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: Color(0xFF342D27),
          ),
        ),
        actions: [
          IconButton(
            tooltip: '날씨 새로고침',
            onPressed: _reloadWeather,
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF8C7059)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<Clothing>>(
        future: clothingVm.clothesFuture,
        builder: (context, clothingSnapshot) {
          if (clothingSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF8C7059)),
            );
          }

          if (clothingSnapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 48,
                      color: Color(0xFFB3A69B),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      '옷장 데이터를 불러오지 못했어요.',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF342D27),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: clothingVm.load,
                      icon: const Icon(Icons.refresh),
                      label: const Text('다시 불러오기'),
                    ),
                  ],
                ),
              ),
            );
          }

          final clothes = clothingSnapshot.data ?? [];

          final top = _findByCategory(clothes, 'top');
          final bottom = _findByCategory(clothes, 'bottom');
          final shoes = _findByCategory(clothes, 'shoes');

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
            children: [
              // 인사말
              const Text(
                '안녕하세요!',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF95877B),
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                '오늘은 어떤 스타일을 입어볼까요?',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: Color(0xFF342D27),
                ),
              ),

              const SizedBox(height: 7),

              Text(
                _todayDate(),
                style: const TextStyle(fontSize: 12, color: Color(0xFF95877B)),
              ),

              const SizedBox(height: 25),

              // 날씨 섹션
              _SectionHeading(
                title: '오늘의 날씨',
                subtitle: '오늘 날씨에 맞는 옷을 준비해 보세요.',
                icon: Icons.wb_sunny_outlined,
              ),

              const SizedBox(height: 13),

              FutureBuilder<Map<String, dynamic>>(
                future: _weatherFuture,
                builder: (context, weatherSnapshot) {
                  if (weatherSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return _WeatherLoadingCard();
                  }

                  if (weatherSnapshot.hasError || !weatherSnapshot.hasData) {
                    return _WeatherErrorCard(onRetry: _reloadWeather);
                  }

                  final weather = weatherSnapshot.data!;

                  final temperature = (weather['temperature_2m'] as num?)
                      ?.round();

                  final feelsLike = (weather['apparent_temperature'] as num?)
                      ?.round();

                  final humidity = (weather['relative_humidity_2m'] as num?)
                      ?.round();

                  final windSpeed = (weather['wind_speed_10m'] as num?)
                      ?.round();

                  final code = (weather['weather_code'] as num?)?.toInt() ?? 0;

                  return _WeatherCard(
                    temperature: temperature,
                    feelsLike: feelsLike,
                    humidity: humidity,
                    windSpeed: windSpeed,
                    description: _weatherDescription(code),
                    icon: _weatherIcon(code),
                  );
                },
              ),

              const SizedBox(height: 28),

              // 今日穿搭
              _SectionHeading(
                title: '오늘의 코디',
                subtitle: '날씨와 옷장 정보를 바탕으로 추천해요.',
                icon: Icons.auto_awesome_outlined,
              ),

              const SizedBox(height: 13),

              FutureBuilder<Map<String, dynamic>>(
                future: _weatherFuture,
                builder: (context, weatherSnapshot) {
                  int? temperature;

                  if (weatherSnapshot.hasData) {
                    temperature =
                        (weatherSnapshot.data!['temperature_2m'] as num?)
                            ?.round();
                  }

                  return _OutfitRecommendationCard(
                    recommendation: _recommendation(temperature, clothes),
                    top: top,
                    bottom: bottom,
                    shoes: shoes,
                  );
                },
              ),

              const SizedBox(height: 28),

              // My Page
              _SectionHeading(
                title: '마이페이지',
                subtitle: '나의 옷장과 코디 현황을 확인해 보세요.',
                icon: Icons.person_outline_rounded,
              ),

              const SizedBox(height: 13),

              FutureBuilder(
                future: outfitVm.outfitsFuture,
                builder: (context, outfitSnapshot) {
                  final outfitCount = outfitSnapshot.data?.length ?? 0;

                  return Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.checkroom_outlined,
                          label: '전체 옷',
                          value: '${clothes.length}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.favorite_border_rounded,
                          label: '즐겨찾기',
                          value: '${clothingVm.favoriteCount}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.style_outlined,
                          label: '저장된 코디',
                          value: outfitSnapshot.hasError
                              ? '--'
                              : '$outfitCount',
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              // 접근성: 애니메이션 줄이기 설정
              Consumer<SettingsViewModel>(
                builder: (context, settings, _) {
                  return Card(
                    elevation: 0,
                    color: const Color(0xFFFFFDF9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                      side: const BorderSide(color: Color(0xFFEAE1D7)),
                    ),
                    child: SwitchListTile(
                      secondary: const Icon(
                        Icons.accessibility_new_rounded,
                        color: Color(0xFF8C7059),
                      ),
                      title: const Text(
                        '애니메이션 줄이기',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF342D27),
                        ),
                      ),
                      subtitle: const Text(
                        '화면 전환과 옷 이미지 애니메이션을 줄입니다.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF95877B),
                        ),
                      ),
                      value: settings.forceReduceMotion,
                      activeThumbColor: const Color(0xFF8C7059),
                      onChanged: settings.setForceReduceMotion,
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // 하단 브랜드 카드
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E9E1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFDF9),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.checkroom_rounded,
                        color: Color(0xFF8C7059),
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 13),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ReWear AI',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF342D27),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '나만의 옷장, 나만의 스타일.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF95877B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFB77D76),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// 섹션 제목
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFF0E9E1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF8C7059), size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF342D27),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: Color(0xFF95877B)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// 天气加载卡片
class _WeatherLoadingCard extends StatelessWidget {
  const _WeatherLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 175,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: Color(0xFF8C7059)),
      ),
    );
  }
}

// 天气错误卡片
class _WeatherErrorCard extends StatelessWidget {
  const _WeatherErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 38,
            color: Color(0xFFB3A69B),
          ),
          const SizedBox(height: 10),
          const Text(
            '날씨 정보를 가져오지 못했어요.',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF59483C),
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('다시 불러오기'),
          ),
        ],
      ),
    );
  }
}

// 天气展示卡片
class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
  });

  final int? temperature;
  final int? feelsLike;
  final int? humidity;
  final int? windSpeed;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEDE2D5), Color(0xFFF8F1E9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 17,
                color: Color(0xFF796B60),
              ),
              SizedBox(width: 5),
              Text(
                '서울, 대한민국',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF796B60),
                ),
              ),
              Spacer(),
              Text(
                'LIVE WEATHER',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: Color(0xFF95877B),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Icon(icon, size: 57, color: const Color(0xFF8C7059)),
              const SizedBox(width: 17),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    temperature == null ? '--°' : '$temperature°C',
                    style: const TextStyle(
                      fontSize: 39,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF342D27),
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF796B60),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 23),

          Container(height: 1, color: const Color(0xFFDCD0C3)),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _WeatherMetric(
                  icon: Icons.thermostat_rounded,
                  label: '체감 온도',
                  value: feelsLike == null ? '--' : '$feelsLike°C',
                ),
              ),
              Expanded(
                child: _WeatherMetric(
                  icon: Icons.water_drop_outlined,
                  label: '습도',
                  value: humidity == null ? '--' : '$humidity%',
                ),
              ),
              Expanded(
                child: _WeatherMetric(
                  icon: Icons.air_rounded,
                  label: '풍속',
                  value: windSpeed == null ? '--' : '$windSpeed km/h',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// 天气指标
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
        Icon(icon, size: 19, color: const Color(0xFF8C7059)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Color(0xFF342D27),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF95877B)),
        ),
      ],
    );
  }
}

// 今日穿搭推荐卡片
class _OutfitRecommendationCard extends StatelessWidget {
  const _OutfitRecommendationCard({
    required this.recommendation,
    required this.top,
    required this.bottom,
    required this.shoes,
  });

  final String recommendation;
  final Clothing? top;
  final Clothing? bottom;
  final Clothing? shoes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFEAE1D7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E9E1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFF8C7059),
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  '오늘의 스타일 제안',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF342D27),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E9E1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'RULE BASED',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF8C7059),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Text(
            recommendation,
            style: const TextStyle(
              fontSize: 12,
              height: 1.6,
              color: Color(0xFF796B60),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              _SuggestedItem(label: '상의', clothing: top),
              _SuggestedItem(label: '하의', clothing: bottom),
              _SuggestedItem(label: '신발', clothing: shoes),
            ],
          ),

          const SizedBox(height: 13),

          const Text(
            '현재 등록된 옷을 바탕으로 생성한 규칙 기반 추천이에요.',
            style: TextStyle(fontSize: 10, color: Color(0xFFB0A397)),
          ),
        ],
      ),
    );
  }
}

// 推荐服装图片
class _SuggestedItem extends StatelessWidget {
  const _SuggestedItem({required this.label, required this.clothing});

  final String label;
  final Clothing? clothing;

  @override
  Widget build(BuildContext context) {
    final item = clothing;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: double.infinity,
                height: 92,
                color: const Color(0xFFF0E9E1),
                child: item == null
                    ? const Icon(
                        Icons.add_rounded,
                        color: Color(0xFFB3A69B),
                        size: 25,
                      )
                    : _LocalOrNetworkImage(image: item.image),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8C7059),
              ),
            ),

            const SizedBox(height: 4),

            Text(
              item?.title ?? '미선택',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Color(0xFF95877B)),
            ),
          ],
        ),
      ),
    );
  }
}

// 兼容本地图片与网络图片
class _LocalOrNetworkImage extends StatelessWidget {
  const _LocalOrNetworkImage({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    if (image.trim().isEmpty) {
      return const Icon(Icons.checkroom_outlined, color: Color(0xFFB3A69B));
    }

    if (image.startsWith('assets/')) {
      return Image.asset(
        image,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return const Icon(
            Icons.image_not_supported_outlined,
            color: Color(0xFFB3A69B),
          );
        },
      );
    }

    return Image.network(
      image,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return const Icon(
          Icons.image_not_supported_outlined,
          color: Color(0xFFB3A69B),
        );
      },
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEAE1D7)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: const Color(0xFF8C7059)),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF342D27),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: Color(0xFF95877B)),
          ),
        ],
      ),
    );
  }
}
