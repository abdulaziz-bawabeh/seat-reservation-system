import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AnimatedGradientBackground({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Alignment _lerpAlignment(double value, Alignment a, Alignment b) {
    return Alignment.lerp(a, b, value) ?? a;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final begin = _lerpAlignment(
          _controller.value,
          Alignment.topLeft,
          Alignment.bottomRight,
        );
        final end = _lerpAlignment(
          _controller.value,
          Alignment.bottomCenter,
          Alignment.topRight,
        );

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: begin,
              end: end,
              colors: const [
                Color(0xFFFFF6EC),
                Color(0xFFFFE4D6),
                Color(0xFFFFE6EA),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -40,
                right: -10,
                child: _bubble(180, AppColors.primary.withOpacity(0.15)),
              ),
              Positioned(
                top: 160,
                left: -50,
                child: _bubble(150, AppColors.secondary.withOpacity(0.14)),
              ),
              Positioned(
                bottom: -70,
                right: 20,
                child: _bubble(200, AppColors.accent.withOpacity(0.12)),
              ),
              Positioned.fill(
                child: Transform.rotate(
                  angle: math.pi * 2 * _controller.value * 0.03,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        radius: 0.95,
                        colors: [
                          Colors.white.withOpacity(0.2),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: widget.padding ?? const EdgeInsets.all(20),
                  child: widget.child,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bubble(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
