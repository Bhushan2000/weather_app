import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import 'dart:ui';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/domain/entities/weather_entity.dart';
import 'package:weather_app/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/presentation/bloc/weather_event.dart';
import 'package:weather_app/presentation/bloc/weather_state.dart';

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

  bool _isDay = true;
  bool _isRainy = false;
  bool _isThunderstorm = false;

  final List<_WindParticle> _particles = List.generate(100, (index) => _WindParticle());
  final List<Offset> _stars = List.generate(40, (index) => Offset(math.Random().nextDouble(), math.Random().nextDouble()));
  final List<_RainParticle> _rainParticles = List.generate(150, (index) => _RainParticle());
  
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

    if (mounted) {
      context.read<WeatherBloc>().add(GetWeatherEvent(position.latitude, position.longitude));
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
  }

  Future<void> _onRefresh() async {
    _getLocationAndFetchWeather();
  }

  void _updateWeatherState(WeatherEntity weather) {
    setState(() {
      int id = weather.weatherId;
      _isRainy = (id >= 500 && id < 600) || (id >= 300 && id < 400);
      _isThunderstorm = (id >= 200 && id < 300);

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
            return const Center(child: CircularProgressIndicator());
          }

          if (state is WeatherError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message, style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _getLocationAndFetchWeather,
                    child: const Text("Retry"),
                  ),
                ],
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
                  _buildCloud(top: 140, size: 90, opacity: _isRainy ? 0.9 : 0.7),
                  _buildCloud(top: 160, size: 120, opacity: _isRainy ? 0.8 : 0.4),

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
                                    weather.cityName,
                                    style: TextStyle(
                                      fontSize: 42,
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
                                  Text(
                                    weather.condition.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 22,
                                      letterSpacing: 4,
                                      fontWeight: FontWeight.bold,
                                      color: _getWeatherColor(),
                                    ),
                                  ),
                                  Text(
                                    "H: ${weather.tempMax.round()}° L: ${weather.tempMin.round()}°",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: _isDay ? Colors.black54 : Colors.white60,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 40),

                            // Sun Schedule Card
                            _buildCelestialCard(
                              title: "Sun Schedule",
                              rise: DateFormat('hh:mm a').format(weather.sunrise),
                              set: DateFormat('hh:mm a').format(weather.sunset),
                              isSun: true,
                              color: Colors.orange,
                              progress: _calculateSunProgress(weather),
                            ),

                            const SizedBox(height: 15),

                            // Moon Schedule Card
                            _buildCelestialCard(
                              title: "Moon Schedule",
                              rise: "---",
                              set: "---",
                              isSun: false,
                              color: Colors.blue.shade200,
                              progress: 0.5, // Mocked
                            ),

                            const SizedBox(height: 25),
                            
                            // Weather Details Grid
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 15,
                              crossAxisSpacing: 15,
                              childAspectRatio: 1.4,
                              children: [
                                _buildDetailCard(Icons.water_drop_outlined, "${weather.humidity}%", "Humidity"),
                                _buildDetailCard(Icons.air_rounded, "${(weather.windSpeed * 3.6).toStringAsFixed(1)} km/h", "Wind"),
                                _buildDetailCard(Icons.compress, "${weather.pressure} hPa", "Pressure"),
                                _buildDetailCard(Icons.visibility_outlined, "${(weather.visibility / 1000).toStringAsFixed(1)} km", "Visibility"),
                              ],
                            ),
                            
                            const SizedBox(height: 20),
                            
                            _buildWideCard(Icons.update, "Updated at $_lastUpdated", "Swipe down to refresh"),
                            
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

          return const Center(child: Text("Start by fetching weather"));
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

  Widget _buildCelestialCard({
    required String title,
    required String rise,
    required String set,
    required bool isSun,
    required Color color,
    required double progress,
  }) {
    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (_isDay ? Colors.white : Colors.black).withOpacity(0.15),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _isDay ? Colors.black87 : Colors.white)),
              Icon(isSun ? Icons.wb_sunny : Icons.nightlight_round, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 60,
            width: double.infinity,
            child: CustomPaint(
              painter: CelestialPathPainter(
                progress: progress,
                color: color,
                isSun: isSun,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Rise", style: TextStyle(color: _isDay ? Colors.black54 : Colors.white60, fontSize: 11)),
                  Text(rise, style: TextStyle(color: _isDay ? Colors.black87 : Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Set", style: TextStyle(color: _isDay ? Colors.black54 : Colors.white60, fontSize: 11)),
                  Text(set, style: TextStyle(color: _isDay ? Colors.black87 : Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildDetailCard(IconData icon, String value, String label) {
    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      decoration: BoxDecoration(
        color: (_isDay ? Colors.white : Colors.black).withOpacity(0.15),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: _isDay ? Colors.black87 : Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _isDay ? Colors.black87 : Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: _isDay ? Colors.black54 : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideCard(IconData icon, String title, String subtitle) {
    return AnimatedContainer(
      duration: const Duration(seconds: 1),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: (_isDay ? Colors.white : Colors.black).withOpacity(0.15),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: _isDay ? Colors.black87 : Colors.white, size: 30),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _isDay ? Colors.black87 : Colors.white)),
              Text(subtitle, style: TextStyle(fontSize: 14, color: _isDay ? Colors.black54 : Colors.white70)),
            ],
          ),
        ],
      ),
    );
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
        child: _FlickeringStar(),
      );
    }).toList();
  }

  Widget _buildCloud({required double top, required double size, required double opacity}) {
    return AnimatedBuilder(
      animation: _cloudController,
      builder: (context, child) {
        double screenWidth = MediaQuery.of(context).size.width;
        double xPos = (screenWidth + size * 2) * _cloudController.value - size;
        return Positioned(
          top: top,
          left: xPos,
          child: Opacity(
            opacity: opacity,
            child: Icon(
              Icons.cloud_rounded, 
              size: size, 
              color: _isRainy ? Colors.grey.shade400 : Colors.white,
            ),
          ),
        );
      },
    );
  }
}

class CelestialPathPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isSun;

  CelestialPathPainter({required this.progress, required this.color, required this.isSun});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    path.moveTo(0, size.height);
    path.quadraticBezierTo(size.width / 2, -size.height * 0.8, size.width, size.height);

    for (PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        double length = 5.0;
        if (draw) {
          canvas.drawPath(metric.extractPath(distance, distance + length), paint);
        }
        distance += length + 5.0;
        draw = !draw;
      }
    }

    double t = progress.clamp(0.0, 1.0);
    double x = math.pow(1 - t, 2) * 0 + 2 * (1 - t) * t * (size.width / 2) + math.pow(t, 2) * size.width;
    double y = math.pow(1 - t, 2) * size.height + 2 * (1 - t) * t * (-size.height * 0.8) + math.pow(t, 2) * size.height;

    final celestialPainter = RealisticCelestialPainter(isSun: isSun, glowIntensity: 0.8);
    canvas.save();
    canvas.translate(x - 15, y - 15);
    celestialPainter.paint(canvas, const Size(30, 30));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class RealisticCelestialPainter extends CustomPainter {
  final bool isSun;
  final double glowIntensity;

  RealisticCelestialPainter({required this.isSun, required this.glowIntensity});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    if (isSun) {
      _drawSun(canvas, center, radius);
    } else {
      _drawMoon(canvas, center, radius);
    }
  }

  void _drawSun(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius * 3.5 * glowIntensity,
      Paint()
        ..color = Colors.orange.withOpacity(0.08 * glowIntensity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20.0),
    );

    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          Colors.yellow.shade100,
          Colors.yellow.shade400,
          Colors.orange.shade700,
        ],
        stops: const [0.0, 0.2, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, sunPaint);
  }

  void _drawMoon(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius * 2.5 * glowIntensity,
      Paint()
        ..color = Colors.blue.shade100.withOpacity(0.15 * glowIntensity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15.0),
    );

    final moonPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.grey.shade50,
          Colors.grey.shade400,
          Colors.grey.shade800,
        ],
        center: const Alignment(-0.4, -0.4),
        radius: 0.9,
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, moonPaint);
  }

  @override
  bool shouldRepaint(covariant RealisticCelestialPainter oldDelegate) => oldDelegate.isSun != isSun;
}

class _FlickeringStar extends StatefulWidget {
  @override
  State<_FlickeringStar> createState() => _FlickeringStarState();
}

class _FlickeringStarState extends State<_FlickeringStar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000 + math.Random().nextInt(2000)),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.1, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        width: 2,
        height: 2,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      ),
    );
  }
}

class _WindParticle {
  late double y, length, speed, opacity;
  _WindParticle() {
    final random = math.Random();
    y = random.nextDouble() * 700 + 50; 
    length = random.nextDouble() * 100 + 50; 
    speed = random.nextDouble() * 1.5 + 0.8; 
    opacity = random.nextDouble() * 0.1 + 0.05; 
  }
}

class _RainParticle {
  late double x, y, length, speed;
  _RainParticle() {
    final random = math.Random();
    x = random.nextDouble();
    y = random.nextDouble();
    length = random.nextDouble() * 25 + 10;
    speed = random.nextDouble() * 0.5 + 0.5;
  }
}

class RainPainter extends CustomPainter {
  final double progress;
  final List<_RainParticle> particles;
  final bool isThunderstorm;

  RainPainter({required this.progress, required this.particles, required this.isThunderstorm});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(isThunderstorm ? 0.6 : 0.4)
      ..strokeWidth = isThunderstorm ? 1.5 : 1.0
      ..strokeCap = StrokeCap.round;

    for (var p in particles) {
      double x = p.x * size.width;
      double y = ((p.y + progress * p.speed) % 1.0) * size.height;
      canvas.drawLine(Offset(x, y), Offset(x - (isThunderstorm ? 4 : 2), y + p.length), paint);
    }
  }

  @override
  bool shouldRepaint(covariant RainPainter oldDelegate) => true;
}

class WindParticlePainter extends CustomPainter {
  final double progress;
  final List<_WindParticle> particles;
  final bool isDay;

  WindParticlePainter({required this.progress, required this.particles, required this.isDay});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2;
    for (var particle in particles) {
      double x = ((progress * particle.speed * size.width * 1.3) % (size.width + particle.length)) - particle.length;
      paint.color = (isDay ? Colors.white : Colors.blue.shade100).withOpacity(particle.opacity);
      canvas.drawLine(Offset(x, particle.y), Offset(x + particle.length, particle.y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant WindParticlePainter oldDelegate) => true;
}

class GrassPainter extends CustomPainter {
  final double windValue;
  final bool isDay, isRainy;

  GrassPainter({required this.windValue, required this.isDay, required this.isRainy});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final random = math.Random(777);

    for (int i = 0; i < 150; i++) {
      double x = random.nextDouble() * size.width;
      double h = 15 + random.nextDouble() * 25;
      paint.color = isDay ? Color.lerp(Colors.green.shade900, Colors.green.shade300, random.nextDouble())! : Color.lerp(const Color(0xFF0A1F11), const Color(0xFF1B3022), random.nextDouble())!;
      if (isRainy) paint.color = Color.lerp(paint.color, Colors.blueGrey.shade900, 0.4)!;
      double totalSway = math.sin(windValue * math.pi * 2 + random.nextDouble() * 2 * math.pi) * 15;
      canvas.drawPath(Path()..moveTo(x, size.height)..quadraticBezierTo(x + totalSway * 0.5, size.height - h * 0.5, x + totalSway, size.height - h), paint);
    }
  }

  @override
  bool shouldRepaint(covariant GrassPainter oldDelegate) => true;
}
