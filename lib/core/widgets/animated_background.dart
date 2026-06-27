import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final wave = math.sin(_controller.value * math.pi);
            return Stack(
              children: [
                _FloatingShape(
                  top: 42 + (wave * 14),
                  right: -58,
                  size: 170,
                  color: colorScheme.primary.withOpacity(0.18),
                ),
                _FloatingShape(
                  bottom: 120 - (wave * 18),
                  left: -42,
                  size: 130,
                  color: Colors.amber.withOpacity(0.16),
                ),
                _FloatingShape(
                  top: 250 - (wave * 10),
                  left: 36,
                  size: 56,
                  color: Colors.green.withOpacity(0.10),
                ),
              ],
            );
          },
        ),
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

class _FloatingShape extends StatelessWidget {
  const _FloatingShape({
    required this.size,
    required this.color,
    this.top,
    this.right,
    this.bottom,
    this.left,
  });

  final double size;
  final Color color;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size / 3),
          ),
        ),
      ),
    );
  }
}
