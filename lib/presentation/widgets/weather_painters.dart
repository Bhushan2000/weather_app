import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import 'package:weather_app/presentation/widgets/weather_particles.dart';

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

class RainPainter extends CustomPainter {
  final double progress;
  final List<RainParticle> particles;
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
  final List<WindParticle> particles;
  final bool isDay;
  final double windSpeed;

  WindParticlePainter({
    required this.progress, 
    required this.particles, 
    required this.isDay,
    required this.windSpeed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2;
    
    int count = (windSpeed * 12).clamp(5, particles.length).toInt();
    double speedMultiplier = 0.4 + (windSpeed / 4.0); 
    double lengthMultiplier = 0.7 + (windSpeed / 15.0);

    for (int i = 0; i < count; i++) {
      var particle = particles[i];
      double currentLength = particle.length * lengthMultiplier;
      double x = ((progress * particle.speed * speedMultiplier * size.width * 1.3) % (size.width + currentLength)) - currentLength;
      
      paint.color = (isDay ? Colors.white : Colors.blue.shade100)
          .withOpacity((particle.opacity * (1 + windSpeed / 10.0)).clamp(0.05, 0.3));
      
      canvas.drawLine(Offset(x, particle.y), Offset(x + currentLength, particle.y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant WindParticlePainter oldDelegate) => 
    oldDelegate.progress != progress || oldDelegate.windSpeed != windSpeed;
}

class GrassPainter extends CustomPainter {
  final double windValue;
  final bool isDay, isRainy;
  final double windSpeed;

  GrassPainter({
    required this.windValue, 
    required this.isDay, 
    required this.isRainy,
    required this.windSpeed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final random = math.Random(777);

    double swayIntensity = 5 + (windSpeed * 4);

    for (int i = 0; i < 150; i++) {
      double x = random.nextDouble() * size.width;
      double h = 15 + random.nextDouble() * 25;
      paint.color = isDay ? Color.lerp(Colors.green.shade900, Colors.green.shade300, random.nextDouble())! : Color.lerp(const Color(0xFF0A1F11), const Color(0xFF1B3022), random.nextDouble())!;
      if (isRainy) paint.color = Color.lerp(paint.color, Colors.blueGrey.shade900, 0.4)!;
      
      double totalSway = math.sin(windValue * math.pi * 2 + random.nextDouble() * 2 * math.pi) * swayIntensity;
      canvas.drawPath(Path()..moveTo(x, size.height)..quadraticBezierTo(x + totalSway * 0.5, size.height - h * 0.5, x + totalSway, size.height - h), paint);
    }
  }

  @override
  bool shouldRepaint(covariant GrassPainter oldDelegate) => 
    oldDelegate.windValue != windValue || oldDelegate.windSpeed != windSpeed;
}

class HumidityPainter extends CustomPainter {
  final double animationValue;
  final double humidity;
  final bool isDay;

  HumidityPainter({required this.animationValue, required this.humidity, required this.isDay});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDay ? Colors.blue : Colors.blue.shade300).withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final path = Path();
    double fillLevel = size.height * (1 - (humidity / 100));
    
    path.moveTo(0, fillLevel);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(i, fillLevel + math.sin((i / size.width * 2 * math.pi) + (animationValue * 2 * math.pi)) * 3);
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant HumidityPainter oldDelegate) => true;
}

class WindFanPainter extends CustomPainter {
  final double animationValue;
  final bool isDay;

  WindFanPainter({required this.animationValue, required this.isDay});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDay ? Colors.black87 : Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    canvas.drawCircle(center, 2, paint..style = PaintingStyle.fill);

    for (int i = 0; i < 3; i++) {
      double angle = (animationValue * 2 * math.pi) + (i * 2 * math.pi / 3);
      canvas.drawLine(
        center,
        Offset(center.dx + math.cos(angle) * radius, center.dy + math.sin(angle) * radius),
        paint..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant WindFanPainter oldDelegate) => true;
}

class PressurePainter extends CustomPainter {
  final double animationValue;
  final bool isDay;

  PressurePainter({required this.animationValue, required this.isDay});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDay ? Colors.black87 : Colors.white).withOpacity(0.2 + (0.3 * animationValue))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, (size.width / 2) * animationValue, paint);
    canvas.drawCircle(center, 4, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant PressurePainter oldDelegate) => true;
}

class VisibilityPainter extends CustomPainter {
  final double animationValue;
  final double visibility;
  final bool isDay;

  VisibilityPainter({required this.animationValue, required this.visibility, required this.isDay});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final color = isDay ? Colors.black87 : Colors.white;

    // Background circle (the range)
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withOpacity(0.05)
        ..style = PaintingStyle.fill,
    );

    // Visibility range circle
    double visibilityProgress = (visibility / 10000).clamp(0.1, 1.0);
    canvas.drawCircle(
      center,
      radius * visibilityProgress,
      Paint()
        ..color = color.withOpacity(0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Scanning Beam
    final beamPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: 0.0,
        endAngle: math.pi * 0.4,
        colors: [color.withOpacity(0.5), color.withOpacity(0)],
        transform: GradientRotation(animationValue * 2 * math.pi),
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(
      center,
      radius * visibilityProgress,
      beamPaint,
    );

    // Depth markers
    for (int i = 1; i <= 3; i++) {
      double r = (radius * visibilityProgress) * (i / 3);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = color.withOpacity(0.05)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5,
      );
    }

    // Center point
    canvas.drawCircle(center, 2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant VisibilityPainter oldDelegate) => true;
}

class HourlyTemperaturePainter extends CustomPainter {
  final List<double> temperatures;
  final bool isDay;
  final double stepX;

  HourlyTemperaturePainter({
    required this.temperatures, 
    required this.isDay,
    this.stepX = 50.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (temperatures.length < 2) return;

    final double minTemp = temperatures.reduce(math.min);
    final double maxTemp = temperatures.reduce(math.max);
    final double range = (maxTemp - minTemp).clamp(1.0, 100.0);

    final List<Offset> points = [];

    for (int i = 0; i < temperatures.length; i++) {
      double x = i * stepX + stepX / 2;
      // Drawing graph in the lower section of the card (below text)
      double graphAreaHeight = size.height * 0.5;
      double y = size.height - 15 - ((temperatures[i] - minTemp) / range * graphAreaHeight);
      points.add(Offset(x, y));
    }

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      final controlPoint1 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p1.dy);
      final controlPoint2 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p2.dy);
      path.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p2.dx, p2.dy);
    }

    // Colorful Gradient Area Fill
    final fillPath = Path.from(path);
    fillPath.lineTo(points.last.dx, size.height);
    fillPath.lineTo(points.first.dx, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          (isDay ? Colors.orange : Colors.blue).withOpacity(0.3),
          (isDay ? Colors.orange : Colors.blue).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    
    canvas.drawPath(fillPath, fillPaint);

    // Colorful Animated-style Line
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          Colors.blue.shade300,
          Colors.cyan.shade300,
          Colors.green.shade300,
          Colors.yellow.shade400,
          Colors.orange.shade400,
          Colors.red.shade400,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, paint);

    // Deviation markers (dots)
    for (var point in points) {
      canvas.drawCircle(
        point, 
        4, 
        Paint()..color = (isDay ? Colors.black : Colors.white).withOpacity(0.15)
      );
      canvas.drawCircle(
        point, 
        2.5,
        Paint()..color = isDay ? Colors.black87 : Colors.white
      );
    }
  }

  @override
  bool shouldRepaint(covariant HourlyTemperaturePainter oldDelegate) => true;
}
