import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:weather_app/presentation/widgets/weather_painters.dart';

class WeatherIcons {
  static Widget getWeatherIcon(String condition, double temp, bool isDay, {double size = 24}) {
    final cond = condition.toLowerCase();
    
    if (temp > 35) return RealisticHeatIcon(size: size);
    if (temp < 0) return RealisticSnowIcon(size: size);
    
    if (cond.contains('thunderstorm') || cond.contains('lightning')) {
      return RealisticThunderstormIcon(size: size);
    }
    if (cond.contains('rain') || cond.contains('drizzle')) {
      return RealisticRainIcon(size: size);
    }
    if (cond.contains('snow')) {
      return RealisticSnowIcon(size: size);
    }
    if (cond.contains('cloud')) {
      return RealisticCloudIcon(size: size, isDay: isDay);
    }
    if (cond.contains('clear')) {
      return isDay ? RealisticSunIcon(size: size) : RealisticMoonIcon(size: size);
    }
    
    return isDay ? RealisticSunIcon(size: size) : RealisticMoonIcon(size: size);
  }
}

class RealisticSunIcon extends StatelessWidget {
  final double size;
  const RealisticSunIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: RealisticCelestialPainter(isSun: true, glowIntensity: 0.5),
      ),
    );
  }
}

class RealisticMoonIcon extends StatelessWidget {
  final double size;
  const RealisticMoonIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: RealisticCelestialPainter(isSun: false, glowIntensity: 0.5),
      ),
    );
  }
}

class RealisticCloudIcon extends StatelessWidget {
  final double size;
  final bool isDay;
  const RealisticCloudIcon({super.key, required this.size, required this.isDay});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: RealisticCloudPainter(isDay: isDay),
      ),
    );
  }
}

class RealisticCloudPainter extends CustomPainter {
  final bool isDay;
  RealisticCloudPainter({required this.isDay});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDay 
          ? [Colors.white, Colors.grey.shade300] 
          : [Colors.blueGrey.shade300, Colors.blueGrey.shade700],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    path.addOval(Rect.fromLTWH(size.width * 0.2, size.height * 0.2, size.width * 0.5, size.height * 0.5));
    path.addOval(Rect.fromLTWH(size.width * 0.4, size.height * 0.1, size.width * 0.5, size.height * 0.6));
    path.addOval(Rect.fromLTWH(size.width * 0.1, size.height * 0.4, size.width * 0.4, size.height * 0.4));
    path.addOval(Rect.fromLTWH(size.width * 0.5, size.height * 0.4, size.width * 0.4, size.height * 0.4));

    canvas.drawShadow(path, Colors.black, 2, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RealisticRainIcon extends StatelessWidget {
  final double size;
  const RealisticRainIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          RealisticCloudIcon(size: size * 0.9, isDay: false),
          Positioned.fill(
            child: CustomPaint(
              painter: MiniRainPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class MiniRainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.shade300
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final random = math.Random(42);
    for (int i = 0; i < 5; i++) {
      double x = size.width * (0.3 + random.nextDouble() * 0.4);
      double y = size.height * (0.6 + random.nextDouble() * 0.2);
      canvas.drawLine(Offset(x, y), Offset(x - 2, y + 5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RealisticSnowIcon extends StatelessWidget {
  final double size;
  const RealisticSnowIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: SnowCrystalPainter(),
      ),
    );
  }
}

class RealisticThunderstormIcon extends StatelessWidget {
  final double size;
  const RealisticThunderstormIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          RealisticCloudIcon(size: size * 0.9, isDay: false),
          Positioned(
            bottom: size * 0.1,
            left: size * 0.4,
            child: SizedBox(
              width: size * 0.4,
              height: size * 0.5,
              child: CustomPaint(
                painter: LightningPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RealisticHeatIcon extends StatelessWidget {
  final double size;
  const RealisticHeatIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RealisticSunIcon(size: size * 0.8),
          Positioned(
             bottom: size * 0.1,
             child: SizedBox(
               width: size * 0.5,
               height: size * 0.5,
               child: CustomPaint(
                 painter: FlamePainter(),
               ),
             ),
          ),
        ],
      ),
    );
  }
}

class RealisticHumidityIcon extends StatelessWidget {
  final double size;
  const RealisticHumidityIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: WaterDropPainter(),
      ),
    );
  }
}

class RealisticWindIcon extends StatelessWidget {
  final double size;
  const RealisticWindIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: WindLinesPainter(),
      ),
    );
  }
}

class RealisticPressureIcon extends StatelessWidget {
  final double size;
  const RealisticPressureIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: GaugePainter(),
      ),
    );
  }
}

class RealisticVisibilityIcon extends StatelessWidget {
  final double size;
  const RealisticVisibilityIcon({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: EyePainter(),
      ),
    );
  }
}

class SnowCrystalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (int i = 0; i < 6; i++) {
      double angle = i * math.pi / 3;
      canvas.drawLine(
        center,
        Offset(center.dx + math.cos(angle) * radius, center.dy + math.sin(angle) * radius),
        paint,
      );
      
      // Small branches
      double branchX = center.dx + math.cos(angle) * radius * 0.6;
      double branchY = center.dy + math.sin(angle) * radius * 0.6;
      
      canvas.drawLine(
        Offset(branchX, branchY),
        Offset(branchX + math.cos(angle + 0.5) * radius * 0.3, branchY + math.sin(angle + 0.5) * radius * 0.3),
        paint,
      );
      canvas.drawLine(
        Offset(branchX, branchY),
        Offset(branchX + math.cos(angle - 0.5) * radius * 0.3, branchY + math.sin(angle - 0.5) * radius * 0.3),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LightningPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.yellow
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width * 0.7, 0);
    path.lineTo(size.width * 0.2, size.height * 0.5);
    path.lineTo(size.width * 0.5, size.height * 0.5);
    path.lineTo(size.width * 0.3, size.height);
    path.lineTo(size.width * 0.8, size.height * 0.4);
    path.lineTo(size.width * 0.5, size.height * 0.4);
    path.close();

    canvas.drawShadow(path, Colors.orange, 5, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FlamePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Colors.red, Colors.orange, Colors.yellow],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    path.moveTo(size.width * 0.5, size.height);
    path.quadraticBezierTo(size.width * 0.1, size.height * 0.7, size.width * 0.3, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.5, 0, size.width * 0.7, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.9, size.height * 0.7, size.width * 0.5, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WaterDropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.blue.shade200, Colors.blue.shade600],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    path.moveTo(size.width * 0.5, 0);
    path.quadraticBezierTo(size.width, size.height * 0.6, size.width * 0.5, size.height);
    path.quadraticBezierTo(0, size.height * 0.6, size.width * 0.5, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WindLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blueGrey.shade300
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path1 = Path();
    path1.moveTo(0, size.height * 0.3);
    path1.quadraticBezierTo(size.width * 0.5, size.height * 0.2, size.width, size.height * 0.3);
    
    final path2 = Path();
    path2.moveTo(size.width * 0.2, size.height * 0.5);
    path2.quadraticBezierTo(size.width * 0.7, size.height * 0.6, size.width, size.height * 0.5);

    final path3 = Path();
    path3.moveTo(0, size.height * 0.7);
    path3.quadraticBezierTo(size.width * 0.4, size.height * 0.8, size.width * 0.8, size.height * 0.7);

    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
    canvas.drawPath(path3, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GaugePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.orange.shade300
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height * 2),
      math.pi,
      math.pi,
      false,
      paint,
    );

    final needlePaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width / 2, size.height),
      Offset(size.width * 0.8, size.height * 0.2),
      needlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EyePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.shade300
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0, size.height / 2);
    path.quadraticBezierTo(size.width / 2, 0, size.width, size.height / 2);
    path.quadraticBezierTo(size.width / 2, size.height, 0, size.height / 2);
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 5, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
