import 'package:flutter/material.dart';
import 'dart:math' as math;

class FlickeringStar extends StatefulWidget {
  const FlickeringStar({super.key});

  @override
  State<FlickeringStar> createState() => _FlickeringStarState();
}

class _FlickeringStarState extends State<FlickeringStar> with SingleTickerProviderStateMixin {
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

class FloatingCloud extends StatelessWidget {
  final double top;
  final double size;
  final double opacity;
  final bool isRainy;
  final Animation<double> animation;

  const FloatingCloud({
    super.key,
    required this.top,
    required this.size,
    required this.opacity,
    required this.isRainy,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        double screenWidth = MediaQuery.of(context).size.width;
        double xPos = (screenWidth + size * 2) * animation.value - size;
        return Positioned(
          top: top,
          left: xPos,
          child: Opacity(
            opacity: opacity,
            child: Icon(
              Icons.cloud_rounded,
              size: size,
              color: isRainy ? Colors.grey.shade400 : Colors.white,
            ),
          ),
        );
      },
    );
  }
}
