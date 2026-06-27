import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../welcome/welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const routeName = '/splash';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bowlScale;
  late final Animation<double> _bowlFade;
  late final Animation<Offset> _lineSlide;
  late final Animation<double> _lineFade;
  late final Animation<double> _smallStarScale;
  late final Animation<double> _bigStarScale;
  late final Animation<double> _logoSettle;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );

    _bowlScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.08, 0.42, curve: Curves.easeOutBack),
    );
    _bowlFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.04, 0.32, curve: Curves.easeOut),
    );
    _lineSlide = Tween<Offset>(
      begin: const Offset(-0.32, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 0.55, curve: Curves.easeOutCubic),
      ),
    );
    _lineFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 0.50, curve: Curves.easeOut),
    );
    _smallStarScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1.18), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 1), weight: 45),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.46, 0.70, curve: Curves.easeOutCubic),
      ),
    );
    _bigStarScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1.25), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1), weight: 45),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.56, 0.82, curve: Curves.easeOutCubic),
      ),
    );
    _logoSettle = Tween<double>(begin: 0.98, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.70, 1, curve: Curves.easeOutCubic),
      ),
    );
    _glow = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.62, 1, curve: Curves.easeOut),
    );

    _start();
  }

  Future<void> _start() async {
    await _controller.forward();
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(WelcomeScreen.routeName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Transform.scale(
                scale: _logoSettle.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _AnimatedLogo(
                      bowlScale: _bowlScale.value,
                      bowlOpacity: _bowlFade.value,
                      lineSlide: _lineSlide.value,
                      lineOpacity: _lineFade.value,
                      smallStarScale: _smallStarScale.value,
                      bigStarScale: _bigStarScale.value,
                      glowOpacity: _glow.value,
                    ),
                    const SizedBox(height: 22),
                    FadeTransition(
                      opacity: _bowlFade,
                      child: Text(
                        'AI Food Companion',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: textColor,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AnimatedLogo extends StatelessWidget {
  const _AnimatedLogo({
    required this.bowlScale,
    required this.bowlOpacity,
    required this.lineSlide,
    required this.lineOpacity,
    required this.smallStarScale,
    required this.bigStarScale,
    required this.glowOpacity,
  });

  final double bowlScale;
  final double bowlOpacity;
  final Offset lineSlide;
  final double lineOpacity;
  final double smallStarScale;
  final double bigStarScale;
  final double glowOpacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: glowOpacity * 0.45,
          child: Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x552563EB),
                  blurRadius: 36,
                  spreadRadius: 8,
                ),
              ],
            ),
          ),
        ),
        Container(
          width: 118,
          height: 118,
          decoration: BoxDecoration(
            color: AppColors.lightPrimaryBlue,
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Color(0x332563EB),
                blurRadius: 28,
                offset: Offset(0, 16),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 29,
                top: 54,
                child: SlideTransition(
                  position: AlwaysStoppedAnimation<Offset>(lineSlide),
                  child: Opacity(
                    opacity: lineOpacity,
                    child: Container(
                      width: 58,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 33,
                top: 63,
                child: Opacity(
                  opacity: bowlOpacity,
                  child: Transform.scale(
                    scale: bowlScale,
                    child: CustomPaint(
                      size: const Size(52, 28),
                      painter: _BowlPainter(),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 30,
                top: 31,
                child: Transform.scale(
                  scale: smallStarScale,
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
              ),
              Positioned(
                left: 34,
                top: 24,
                child: Transform.scale(
                  scale: bigStarScale,
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BowlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.lightYellow
      ..style = PaintingStyle.fill;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final path = Path()
      ..moveTo(rect.left + 4, rect.top + 2)
      ..quadraticBezierTo(
        rect.center.dx,
        rect.bottom + 18,
        rect.right - 4,
        rect.top + 2,
      )
      ..close();
    canvas.drawPath(path, paint);

    final rimPaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 0, size.width - 4, 8),
        const Radius.circular(999),
      ),
      rimPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
