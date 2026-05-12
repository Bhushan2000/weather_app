import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/domain/entities/weather_entity.dart';
import 'package:weather_app/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/presentation/bloc/weather_event.dart';
import 'package:weather_app/presentation/bloc/weather_state.dart';
import 'package:weather_app/presentation/widgets/weather_particles.dart';
import 'package:weather_app/presentation/widgets/weather_painters.dart';
import 'package:weather_app/presentation/widgets/weather_cards.dart';
import 'package:weather_app/presentation/widgets/weather_animations.dart';
import 'package:weather_app/presentation/widgets/weather_loading_animation.dart';
import 'package:weather_app/utils/weather_icons.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with TickerProviderStateMixin {
  late AnimationController _windController;
  late AnimationController _celestialController;
  late AnimationController _cloudController;
  late AnimationController _rainController;
  late AnimationController _lightningController;
  late AnimationController _particleController;
  
  // Detail animations
  late AnimationController _humidityController;
  late AnimationController _windFanController;
  late AnimationController _pressureController;
  late AnimationController _visibilityController;
  late AnimationController _uvIndexController;
  late AnimationController _aqiController;
  late AnimationController _rainProbController;

  bool _isDay = true;
  bool _isRainy = false;
  bool _isThunderstorm = false;
  double _currentWindSpeed = 2.0;
  String _currentAddress = "Loading...";

  final List<WindParticle> _particles = List.generate(200, (index) => WindParticle());
  final List<Offset> _stars = List.generate(40, (index) => Offset(math.Random().nextDouble(), math.Random().nextDouble()));
  final List<RainParticle> _rainParticles = List.generate(150, (index) => RainParticle());
  
  Timer? _lightningTimer;
  String _lastUpdated = "";

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _getLocationAndFetchWeather();
  }

  void _getLocationAndFetchWeather() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low,
    );

    _getAddressFromLatLng(position.latitude, position.longitude);

    if (mounted) {
      context.read<WeatherBloc>().add(GetWeatherEvent(position.latitude, position.longitude));
    }
  }

  Future<void> _getAddressFromLatLng(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        if (mounted) {
          setState(() {
            // Using subLocality to get area/neighborhood (e.g., Subhash Nagar)
            String subLocality = place.subLocality ?? "";
            String locality = place.locality ?? "";
            
            if (subLocality.isNotEmpty) {
              _currentAddress = "$subLocality, $locality";
            } else {
              _currentAddress = locality;
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Geocoding error: $e");
    }
  }

  void _initAnimations() {
    _windController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _celestialController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
      value: _isDay ? 0.0 : 1.0,
    );

    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _rainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _lightningController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _humidityController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _windFanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _pressureController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _visibilityController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _uvIndexController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _aqiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _rainProbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  Future<void> _onRefresh() async {
    _getLocationAndFetchWeather();
  }

  void _updateWeatherState(WeatherEntity weather) {
    setState(() {
      // Fallback to API's cityName if geocoding failed or is still loading
      if (_currentAddress == "Loading...") {
        _currentAddress = weather.cityName;
      }

      int id = weather.weatherId;
      _isRainy = (id >= 500 && id < 600) || (id >= 300 && id < 400);
      _isThunderstorm = (id >= 200 && id < 300);
      _currentWindSpeed = weather.windSpeed;

      int now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      int sunrise = weather.sunrise.millisecondsSinceEpoch ~/ 1000;
      int sunset = weather.sunset.millisecondsSinceEpoch ~/ 1000;

      _isDay = now >= sunrise && now <= sunset;
      _celestialController.animateTo(_isDay ? 0.0 : 1.0);

      if (_isThunderstorm) {
        _startLightningCycle();
      } else {
        _lightningTimer?.cancel();
      }

      _updateTimestamp();
    });
  }

  void _updateTimestamp() {
    final now = DateTime.now();
    _lastUpdated = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
  }

  void _startLightningCycle() {
    _lightningTimer?.cancel();
    _lightningTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_isThunderstorm && math.Random().nextDouble() > 0.6) {
        _lightningController.forward(from: 0).then((_) => _lightningController.reverse());
      }
    });
  }

  @override
  void dispose() {
    _windController.dispose();
    _celestialController.dispose();
    _cloudController.dispose();
    _rainController.dispose();
    _lightningController.dispose();
    _particleController.dispose();
    _humidityController.dispose();
    _windFanController.dispose();
    _pressureController.dispose();
    _visibilityController.dispose();
    _uvIndexController.dispose();
    _aqiController.dispose();
    _rainProbController.dispose();
    _lightningTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: BlocConsumer<WeatherBloc, WeatherState>(
        listener: (context, state) {
          if (state is WeatherLoaded) {
            _updateWeatherState(state.weather);
          }
        },
        builder: (context, state) {
          if (state is WeatherLoading) {
            return const WeatherLoadingAnimation();
          }

          if (state is WeatherError) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue.shade900, Colors.blue.shade400],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 80, color: Colors.white70),
                    const SizedBox(height: 20),
                    Text(
                      state.message, 
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.blue.shade900,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      ),
                      onPressed: _getLocationAndFetchWeather,
                      child: const Text("RETRY", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is WeatherLoaded) {
            final weather = state.weather;
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: Stack(
                children: [
                  // 1. Sky Gradient
                  AnimatedContainer(
                    duration: const Duration(seconds: 2),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: _getSkyColors(),
                      ),
                    ),
                  ),

                  // 1.2 Lightning Overlay
                  AnimatedBuilder(
                    animation: _lightningController,
                    builder: (context, child) {
                      return Container(
                        color: Colors.white.withOpacity(_lightningController.value * 0.4),
                      );
                    },
                  ),

                  // 1.5 Flickering Stars (Night only)
                  if (!_isDay && !_isRainy) ..._buildStars(size),

                  // 2. Celestial Body
                  AnimatedPositioned(
                    duration: const Duration(seconds: 2),
                    curve: Curves.easeInOutCubic,
                    top: _isDay ? 100 : 80,
                    right: _isDay ? 60 : size.width - 150,
                    child: Opacity(
                      opacity: _isRainy ? 0.2 : 1.0,
                      child: SizedBox(
                        width: 100,
                        height: 100,
                        child: CustomPaint(
                          painter: RealisticCelestialPainter(
                            isSun: _isDay,
                            glowIntensity: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. Floating Clouds
                  FloatingCloud(top: 140, size: 90, opacity: _isRainy ? 0.9 : 0.7, isRainy: _isRainy, animation: _cloudController),
                  FloatingCloud(top: 160, size: 120, opacity: _isRainy ? 0.8 : 0.4, isRainy: _isRainy, animation: _cloudController),

                  // 4. Blowing Wind Particles
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _particleController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: WindParticlePainter(
                            progress: _particleController.value,
                            particles: _particles,
                            isDay: _isDay,
                            windSpeed: _currentWindSpeed,
                          ),
                        );
                      },
                    ),
                  ),

                  // 5. Landscape
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(seconds: 2),
                          height: 100,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _getHillColor(),
                            borderRadius: BorderRadius.vertical(top: Radius.elliptical(size.width * 1.5, 150)),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          height: 160,
                          child: AnimatedBuilder(
                            animation: _windController,
                            builder: (context, child) {
                              return CustomPaint(
                                painter: GrassPainter(
                                  windValue: _windController.value,
                                  isDay: _isDay,
                                  isRainy: _isRainy,
                                  windSpeed: _currentWindSpeed,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 5.5 Rain Layer
                  if (_isRainy)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _rainController,
                        builder: (context, child) {
                          return CustomPaint(
                            painter: RainPainter(
                              progress: _rainController.value,
                              particles: _rainParticles,
                              isThunderstorm: _isThunderstorm,
                            ),
                          );
                        },
                      ),
                    ),

                  // --- Scrollable UI Overlay ---
                  SafeArea(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 40),
                        child: Column(
                          children: [
                            // Header Section
                            AnimatedAlign(
                              duration: const Duration(seconds: 2),
                              curve: Curves.easeInOutCubic,
                              alignment: _isDay ? Alignment.centerLeft : Alignment.centerRight,
                              child: Column(
                                crossAxisAlignment: _isDay ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _currentAddress,
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900,
                                      color: _isDay ? Colors.black87 : Colors.white,
                                      shadows: [
                                        Shadow(
                                          color: (_isDay ? Colors.white : Colors.black).withOpacity(0.3),
                                          blurRadius: 15,
                                        )
                                      ],
                                    ),
                                  ),
                                  Text(
                                    DateFormat('EEEE, d MMMM').format(DateTime.now()),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      letterSpacing: 1.5,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 30),
                                  Text(
                                    "${weather.temperature.round()}°",
                                    style: TextStyle(
                                      fontSize: 100,
                                      height: 1,
                                      fontWeight: FontWeight.w100,
                                      color: _isDay ? Colors.black87 : Colors.white,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      WeatherIcons.getWeatherIcon(weather.condition, weather.temperature, _isDay, size: 28),
                                      const SizedBox(width: 10),
                                      Text(
                                        weather.condition.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 22,
                                          letterSpacing: 4,
                                          fontWeight: FontWeight.bold,
                                          color: _getWeatherColor(),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    "↑ ${weather.tempMax.round()}° / ↓ ${weather.tempMin.round()}°",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: _isDay ? Colors.black54 : Colors.white60,
                                    ),
                                  ),
                                  Text(
                                    "Feels like ${weather.feelsLike.round()}°",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: _isDay ? Colors.black54 : Colors.white60,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 40),

                            // 1. Hourly Forecast Card (Glassmorphic)
                            HourlyTemperatureCard(hourly: weather.hourly, isDay: _isDay),

                            const SizedBox(height: 15),

                            // 2. Sun Schedule Card
                            CelestialScheduleCard(
                              title: "Sun Schedule",
                              rise: DateFormat('hh:mm a').format(weather.sunrise),
                              set: DateFormat('hh:mm a').format(weather.sunset),
                              isSun: true,
                              color: Colors.orange,
                              progress: _calculateSunProgress(weather),
                              isDay: _isDay,
                            ),

                            const SizedBox(height: 15),

                            // 3. Weekly Forecast Card (Glassmorphic)
                            WeeklyTemperatureCard(
                              daily: weather.daily, 
                              isDay: _isDay,
                              currentTemp: weather.temperature,
                            ),

                            const SizedBox(height: 25),

                            // 4. Weather Details Grid
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 15,
                              crossAxisSpacing: 15,
                              childAspectRatio: 1.2,
                              children: [
                                WeatherDetailCard(
                                  icon: Icons.water_drop_outlined,
                                  value: "${weather.humidity}%",
                                  label: "Humidity",
                                  isDay: _isDay,
                                  animatedGraphic: AnimatedBuilder(
                                    animation: _humidityController,
                                    builder: (context, child) => CustomPaint(
                                      painter: HumidityPainter(
                                        animationValue: _humidityController.value,
                                        humidity: weather.humidity.toDouble(),
                                        isDay: _isDay,
                                      ),
                                      size: const Size(40, 40),
                                    ),
                                  ),
                                ),
                                WeatherDetailCard(
                                  icon: Icons.air_rounded,
                                  value: "${(weather.windSpeed * 3.6).toStringAsFixed(1)} km/h",
                                  label: "Wind",
                                  isDay: _isDay,
                                  animatedGraphic: AnimatedBuilder(
                                    animation: _windFanController,
                                    builder: (context, child) => CustomPaint(
                                      painter: WindFanPainter(
                                        animationValue: _windFanController.value,
                                        isDay: _isDay,
                                      ),
                                      size: const Size(40, 40),
                                    ),
                                  ),
                                ),
                                WeatherDetailCard(
                                  icon: Icons.compress,
                                  value: "${weather.pressure} hPa",
                                  label: "Pressure",
                                  isDay: _isDay,
                                  animatedGraphic: AnimatedBuilder(
                                    animation: _pressureController,
                                    builder: (context, child) => CustomPaint(
                                      painter: PressurePainter(
                                        animationValue: _pressureController.value,
                                        isDay: _isDay,
                                      ),
                                      size: const Size(40, 40),
                                    ),
                                  ),
                                ),
                                WeatherDetailCard(
                                  icon: Icons.visibility_outlined,
                                  value: "${(weather.visibility / 1000).toStringAsFixed(1)} km",
                                  label: "Visibility",
                                  isDay: _isDay,
                                  animatedGraphic: AnimatedBuilder(
                                    animation: _visibilityController,
                                    builder: (context, child) => CustomPaint(
                                      painter: VisibilityPainter(
                                        animationValue: _visibilityController.value,
                                        visibility: weather.visibility,
                                        isDay: _isDay,
                                      ),
                                      size: const Size(40, 40),
                                    ),
                                  ),
                                ),
                                WeatherDetailCard(
                                  icon: Icons.wb_sunny_outlined,
                                  value: "${weather.uvIndex.toStringAsFixed(1)}",
                                  label: "UV Index",
                                  isDay: _isDay,
                                  animatedGraphic: AnimatedBuilder(
                                    animation: _uvIndexController,
                                    builder: (context, child) => CustomPaint(
                                      painter: UvIndexPainter(
                                        animationValue: _uvIndexController.value,
                                        uvIndex: weather.uvIndex,
                                        isDay: _isDay,
                                      ),
                                      size: const Size(40, 40),
                                    ),
                                  ),
                                ),
                                WeatherDetailCard(
                                  icon: Icons.air_outlined,
                                  value: "${weather.aqi}",
                                  label: "Air Quality",
                                  isDay: _isDay,
                                  animatedGraphic: AnimatedBuilder(
                                    animation: _aqiController,
                                    builder: (context, child) => CustomPaint(
                                      painter: AqiPainter(
                                        animationValue: _aqiController.value,
                                        aqi: weather.aqi,
                                        isDay: _isDay,
                                      ),
                                      size: const Size(40, 40),
                                    ),
                                  ),
                                ),
                                WeatherDetailCard(
                                  icon: Icons.umbrella_outlined,
                                  value: "${weather.rainProbability}%",
                                  label: "Precipitation",
                                  isDay: _isDay,
                                  animatedGraphic: AnimatedBuilder(
                                    animation: _rainProbController,
                                    builder: (context, child) => CustomPaint(
                                      painter: RainProbPainter(
                                        animationValue: _rainProbController.value,
                                        probability: weather.rainProbability.toDouble(),
                                        isDay: _isDay,
                                      ),
                                      size: const Size(40, 40),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            WeatherWideCard(icon: Icons.update, title: "Updated at $_lastUpdated", subtitle: "Swipe down to refresh", isDay: _isDay),

                            const SizedBox(height: 140),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const WeatherLoadingAnimation();
        },
      ),
    );
  }

  double _calculateSunProgress(WeatherEntity weather) {
    int now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    int sunrise = weather.sunrise.millisecondsSinceEpoch ~/ 1000;
    int sunset = weather.sunset.millisecondsSinceEpoch ~/ 1000;

    if (now < sunrise) return 0.0;
    if (now > sunset) return 1.0;
    return ((now - sunrise) / (sunset - sunrise)).clamp(0.0, 1.0);
  }

  List<Color> _getSkyColors() {
    if (_isThunderstorm) return [const Color(0xFF141E30), const Color(0xFF243B55)];
    if (_isRainy) return _isDay ? [Colors.blueGrey.shade400, Colors.blueGrey.shade100] : [const Color(0xFF0F2027), const Color(0xFF2C5364)];
    return _isDay ? [Colors.blue.shade400, Colors.lightBlue.shade100] : [const Color(0xFF0F2027), const Color(0xFF203A43)];
  }

  Color _getHillColor() {
    if (_isThunderstorm) return const Color(0xFF0D1B12);
    if (_isRainy) return _isDay ? Colors.green.shade900 : const Color(0xFF0A1F11);
    return _isDay ? Colors.green.shade700 : const Color(0xFF1B3022);
  }

  Color _getWeatherColor() {
    if (_isThunderstorm) return Colors.deepPurple.shade200;
    if (_isRainy) return Colors.blue.shade200;
    return _isDay ? Colors.orange.shade800 : Colors.blue.shade200;
  }



  List<Widget> _buildStars(Size size) {
    return _stars.map((star) {
      return Positioned(
        left: star.dx * size.width,
        top: star.dy * size.height * 0.5,
        child: const FlickeringStar(),
      );
    }).toList();
  }
}
