import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:weather_app/presentation/widgets/weather_painters.dart';

class WeatherLoadingAnimation extends StatefulWidget {
  const WeatherLoadingAnimation({super.key});

  @override
  State<WeatherLoadingAnimation> createState() => _WeatherLoadingAnimationState();
}

class _WeatherLoadingAnimationState extends State<WeatherLoadingAnimation> with TickerProviderStateMixin {
  late AnimationController _sceneController;
  late AnimationController _textController;
  late bool _isDay;

  @override
  void initState() {
    super.initState();
    final hour = DateTime.now().hour;
    _isDay = hour >= 6 && hour < 18;

    // Scene controller for subtle floating elements
    _sceneController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    // Text and progress bar controller
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _sceneController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final skyColors = _isDay 
        ? [const Color(0xFF4FACFE), const Color(0xFF00F2FE)]
        : [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: skyColors,
          ),
        ),
        child: Stack(
          children: [
            // 1. Background Elements (Stars or Subtle Rays)
            if (!_isDay) ..._buildStars(size),
            if (_isDay) _buildSunRays(size),

            // 2. Celestial Body (Slow, gentle float - no irritating pulse)
            AnimatedBuilder(
              animation: _sceneController,
              builder: (context, child) {
                final t = _sceneController.value;
                // Move in a very gentle figure-8 or slight float
                final xOffset = math.sin(t * 2 * math.pi) * 8;
                final yOffset = math.cos(t * 2 * math.pi) * 5;
                
                return Positioned(
                  top: 120 + yOffset,
                  right: 60 + xOffset,
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: CustomPaint(
                      painter: RealisticCelestialPainter(
                        isSun: _isDay,
                        glowIntensity: 0.6, // Static glow for better UX
                      ),
                    ),
                  ),
                );
              },
            ),

            // 3. Parallax Cloud Layers (Far - Slower)
            ...List.generate(4, (index) => _ParallaxCloud(
              speed: 0.15 + (index * 0.05),
              top: 100.0 + (index * 120),
              size: 50.0 + (index * 20),
              opacity: 0.15,
              isDay: _isDay,
            )),

            // 4. Parallax Cloud Layers (Middle - Faster)
            ...List.generate(3, (index) => _ParallaxCloud(
              speed: 0.3 + (index * 0.1),
              top: 150.0 + (index * 150),
              size: 100.0 + (index * 40),
              opacity: 0.25,
              isDay: _isDay,
            )),

            // 5. Shooting Stars (Occasional - Night only)
            if (!_isDay) const _ShootingStarLayer(),

            // 6. Immersive Bottom Loading UI
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.only(bottom: 80),
                width: size.width * 0.8,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _textController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: 0.6 + (0.4 * math.sin(_textController.value * math.pi)),
                          child: Text(
                            "FETCHING WEATHER",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Colors.white.withOpacity(0.9),
                              letterSpacing: 8,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    // Elegant Modern Progress Bar
                    Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _textController,
                          builder: (context, child) {
                            return FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: _textController.value,
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withOpacity(0),
                                      Colors.white,
                                      Colors.white.withOpacity(0),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.5),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "Synchronizing with local satellites...",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.5),
                        fontStyle: FontStyle.italic,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStars(Size size) {
    final random = math.Random(123);
    return List.generate(40, (index) {
      return Positioned(
        left: random.nextDouble() * size.width,
        top: random.nextDouble() * size.height * 0.7,
        child: _SmallStar(delay: random.nextDouble()),
      );
    });
  }

  Widget _buildSunRays(Size size) {
    return Positioned(
      top: 70,
      right: 10,
      child: IgnorePointer(
        child: _SunRaysRotation(),
      ),
    );
  }
}

class _ParallaxCloud extends StatefulWidget {
  final double speed;
  final double top;
  final double size;
  final double opacity;
  final bool isDay;

  const _ParallaxCloud({
    required this.speed,
    required this.top,
    required this.size,
    required this.opacity,
    required this.isDay,
  });

  @override
  State<_ParallaxCloud> createState() => _ParallaxCloudState();
}

class _ParallaxCloudState extends State<_ParallaxCloud> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Variation in speed to prevent "fixed" look
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: (25 / widget.speed).toInt()),
    )..repeat();
    // Start at random position
    _controller.value = math.Random().nextDouble();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final screenWidth = MediaQuery.of(context).size.width;
        final xPos = (screenWidth + widget.size * 3) * _controller.value - widget.size * 2;
        return Positioned(
          top: widget.top,
          left: xPos,
          child: Opacity(
            opacity: widget.opacity,
            child: Icon(
              Icons.cloud_rounded,
              size: widget.size,
              color: widget.isDay ? Colors.white : Colors.blueGrey.shade200,
            ),
          ),
        );
      },
    );
  }
}

class _SmallStar extends StatefulWidget {
  final double delay;
  const _SmallStar({required this.delay});

  @override
  State<_SmallStar> createState() => _SmallStarState();
}

class _SmallStarState extends State<_SmallStar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500 + (widget.delay * 1000).toInt()),
    )..repeat(reverse: true);
    _controller.value = widget.delay;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: 0.1 + (0.5 * _controller.value),
          child: Container(
            width: 1.5,
            height: 1.5,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}

class _SunRaysRotation extends StatefulWidget {
  @override
  State<_SunRaysRotation> createState() => _SunRaysRotationState();
}

class _SunRaysRotationState extends State<_SunRaysRotation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: CustomPaint(
        size: const Size(250, 250),
        painter: _SunRayPainter(),
      ),
    );
  }
}

class _SunRayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    const rayCount = 12;
    const angleStep = (2 * math.pi) / rayCount;

    for (int i = 0; i < rayCount; i++) {
      final path = Path();
      final startAngle = i * angleStep;
      path.moveTo(center.dx, center.dy);
      path.lineTo(
        center.dx + math.cos(startAngle - 0.08) * 400,
        center.dy + math.sin(startAngle - 0.08) * 400,
      );
      path.lineTo(
        center.dx + math.cos(startAngle + 0.08) * 400,
        center.dy + math.sin(startAngle + 0.08) * 400,
      );
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShootingStarLayer extends StatefulWidget {
  const _ShootingStarLayer();

  @override
  State<_ShootingStarLayer> createState() => _ShootingStarLayerState();
}

class _ShootingStarLayerState extends State<_ShootingStarLayer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late double _startX, _startY, _endX, _endY;
  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _reset();
    _startTimer();
  }

  void _reset() {
    _startX = _random.nextDouble() * 300;
    _startY = _random.nextDouble() * 200;
    _endX = _startX + 150 + _random.nextDouble() * 100;
    _endY = _startY + 100 + _random.nextDouble() * 100;
  }

  void _startTimer() {
    Future.delayed(Duration(seconds: 3 + _random.nextInt(6)), () {
      if (mounted) {
        _reset();
        _controller.forward(from: 0).then((_) => _startTimer());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.value == 0 || _controller.value == 1) return const SizedBox();
        final x = ui.lerpDouble(_startX, _endX, _controller.value)!;
        final y = ui.lerpDouble(_startY, _endY, _controller.value)!;
        
        return Positioned(
          left: x,
          top: y,
          child: Transform.rotate(
            angle: math.atan2(_endY - _startY, _endX - _startX),
            child: Container(
              width: 60 * (1 - _controller.value),
              height: 1.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.white.withOpacity(0.8), Colors.white.withOpacity(0)],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
