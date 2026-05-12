import 'dart:math' as math;

class WindParticle {
  late double y, length, speed, opacity;
  WindParticle() {
    final random = math.Random();
    y = random.nextDouble() * 700 + 50; 
    length = random.nextDouble() * 100 + 50; 
    speed = random.nextDouble() * 1.5 + 0.8; 
    opacity = random.nextDouble() * 0.1 + 0.05; 
  }
}

class RainParticle {
  late double x, y, length, speed;
  RainParticle() {
    final random = math.Random();
    x = random.nextDouble();
    y = random.nextDouble();
    length = random.nextDouble() * 25 + 10;
    speed = random.nextDouble() * 0.5 + 0.5;
  }
}
