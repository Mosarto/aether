import 'package:aether/utils/app_theme_extensions.dart';
import 'dart:math';
import 'package:flutter/material.dart';

class ChatBackground extends StatefulWidget {
  final bool isActive;

  const ChatBackground({super.key, this.isActive = true});

  @override
  State<ChatBackground> createState() => _ChatBackgroundState();
}

class _ChatBackgroundState extends State<ChatBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _entranceController;
  late Animation<double> _entranceCurve;
  List<_StarParticle>? _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 120),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _entranceCurve = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    if (widget.isActive) {
      _entranceController.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant ChatBackground oldWidget) {
    if (widget.isActive && !oldWidget.isActive) {
      _entranceController.forward(from: 0.0);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _controller.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_particles == null || _particles!.isEmpty) {
          _particles = _generateStarField(constraints.biggest);
        }

        return RepaintBoundary(
          child: CustomPaint(
            painter: _ChatBackgroundPainter(
              repaint: Listenable.merge([_controller, _entranceController]),
              animation: _controller,
              entranceCurve: _entranceCurve,
              particles: _particles!,
              backgroundColor: context.colors.background,
              vignetteColor: context.colors.vignetteDark,
              particleColor: context.colors.particleColor,
            ),
            size: Size.infinite,
          ),
        );
      },
    );
  }

  List<_StarParticle> _generateStarField(Size size) {
    final rand = Random(42);
    final List<_StarParticle> stars = [];

    for (int i = 0; i < 100; i++) {
      stars.add(
        _StarParticle(
          x: rand.nextDouble() * size.width,
          yStart: rand.nextDouble() * size.height,
          cycles: 1,
          size: rand.nextDouble() * 0.8 + 0.3,
          opacity: rand.nextDouble() * 0.25 + 0.05,
          color: _pickStarColor(rand),
          wobbleCycles: rand.nextInt(3) + 1,
          wobbleAmount: rand.nextDouble() * 3 + 1,
          hasGlow: false,
          twinkleCycles: rand.nextInt(4) + 2,
        ),
      );
    }

    for (int i = 0; i < 60; i++) {
      final isStar = rand.nextDouble() > 0.5;
      stars.add(
        _StarParticle(
          x: rand.nextDouble() * size.width,
          yStart: rand.nextDouble() * size.height,
          cycles: rand.nextInt(2) + 1,
          size: isStar
              ? rand.nextDouble() * 1.2 +
                    0.6
              : rand.nextDouble() * 1.8 + 0.8,
          opacity: isStar
              ? rand.nextDouble() * 0.5 +
                    0.25
              : rand.nextDouble() * 0.2 + 0.08,
          color: _pickStarColor(rand),
          wobbleCycles: rand.nextInt(4) + 2,
          wobbleAmount: rand.nextDouble() * 8 + 3,
          hasGlow: isStar && rand.nextDouble() > 0.4,
          twinkleCycles: rand.nextInt(6) + 3,
        ),
      );
    }

    for (int i = 0; i < 25; i++) {
      stars.add(
        _StarParticle(
          x: rand.nextDouble() * size.width,
          yStart: rand.nextDouble() * size.height,
          cycles: rand.nextInt(2) + 2,
          size: rand.nextDouble() * 1.5 + 1.0,
          opacity: rand.nextDouble() * 0.4 + 0.4,
          color: _pickStarColor(rand),
          wobbleCycles: rand.nextInt(5) + 3,
          wobbleAmount: rand.nextDouble() * 12 + 5,
          hasGlow: true,
          twinkleCycles: rand.nextInt(8) + 4,
        ),
      );
    }

    return stars;
  }

  Color _pickStarColor(Random rand) {
    final roll = rand.nextDouble();
    if (roll > 0.8) return context.colors.particleColor;
    if (roll > 0.4) return context.colors.accentSecondary;
    return context.colors.accentPrimary;
  }
}

class _StarParticle {
  final double x;
  final double yStart;
  final int cycles;
  final double size;
  final double opacity;
  final Color color;
  final int wobbleCycles;
  final double wobbleAmount;
  final bool hasGlow;
  final int twinkleCycles;

  late final Color coreColor = color.withValues(alpha: opacity);
  late final Color? glowColor = hasGlow
      ? color.withValues(alpha: opacity * 0.4)
      : null;
  late final Color? softGlowColor = hasGlow
      ? color.withValues(alpha: opacity * 0.2)
      : null;

  _StarParticle({
    required this.x,
    required this.yStart,
    required this.cycles,
    required this.size,
    required this.opacity,
    required this.color,
    required this.wobbleCycles,
    required this.wobbleAmount,
    required this.hasGlow,
    required this.twinkleCycles,
  });
}

class _ChatBackgroundPainter extends CustomPainter {
  final Animation<double> animation;
  final Animation<double> entranceCurve;
  final List<_StarParticle> particles;
  final Color backgroundColor;
  final Color vignetteColor;
  final Color particleColor;

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _glowPaint = Paint()..style = PaintingStyle.fill;
  final Paint _softGlowPaint = Paint()..style = PaintingStyle.fill;
  final Paint _layerPaint = Paint();

  Size? _lastSize;
  Paint? _vignettePaint;

  _ChatBackgroundPainter({
    required Listenable repaint,
    required this.animation,
    required this.entranceCurve,
    required this.particles,
    required this.backgroundColor,
    required this.vignetteColor,
    required this.particleColor,
  }) : super(repaint: repaint);

  void _rebuildVignette(Size size) {
    _lastSize = size;
    _vignettePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          particleColor.withValues(alpha: 0.04),
          Colors.transparent,
          vignetteColor.withValues(alpha: 0.5),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final animationValue = animation.value;
    final entranceValue = entranceCurve.value;

    canvas.drawColor(backgroundColor, BlendMode.srcOver);

    if (entranceValue <= 0) return;

    final bool isSettled = entranceValue >= 1.0;
    for (var p in particles) {
      double travelDistance = animationValue * (size.height / 2) * p.cycles;
      double burstOffset = isSettled
          ? 0.0
          : (1.0 - entranceValue) * size.height * -0.2 * p.cycles;

      double currentY = (p.yStart - travelDistance - burstOffset) % size.height;
      if (currentY < 0) currentY += size.height;

      double wobble =
          sin(animationValue * pi * 2 * p.wobbleCycles) * p.wobbleAmount;
      double currentX = p.x + wobble;

      final pos = Offset(currentX, currentY);

      if (isSettled) {
        double twinkle =
            (sin(animationValue * pi * 2 * p.twinkleCycles) + 1) / 2;
        double twinkleMult = 0.6 + twinkle * 0.4;

        if (p.hasGlow) {
          _softGlowPaint.color = p.softGlowColor!.withValues(
            alpha: p.opacity * 0.2 * twinkleMult,
          );
          canvas.drawCircle(pos, p.size * 3.5, _softGlowPaint);

          _glowPaint.color = p.glowColor!.withValues(
            alpha: p.opacity * 0.4 * twinkleMult,
          );
          canvas.drawCircle(pos, p.size * 2, _glowPaint);
        }

        _fillPaint.color = p.coreColor.withValues(
          alpha: p.opacity * twinkleMult,
        );
        canvas.drawCircle(pos, p.size, _fillPaint);
      } else {
        double twinkle =
            (sin(animationValue * pi * 2 * p.twinkleCycles) + 1) / 2;
        double currentOpacity =
            p.opacity * (0.6 + twinkle * 0.4) * entranceValue;

        if (p.hasGlow) {
          _softGlowPaint.color = p.color.withValues(
            alpha: currentOpacity * 0.2,
          );
          canvas.drawCircle(pos, p.size * 3.5, _softGlowPaint);

          _glowPaint.color = p.color.withValues(alpha: currentOpacity * 0.4);
          canvas.drawCircle(pos, p.size * 2, _glowPaint);
        }

        _fillPaint.color = p.color.withValues(alpha: currentOpacity);
        canvas.drawCircle(pos, p.size, _fillPaint);
      }
    }

    if (_lastSize != size) {
      _rebuildVignette(size);
    }

    if (entranceValue > 0) {
      if (entranceValue >= 1.0) {
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, size.height),
          _vignettePaint!,
        );
      } else {
        final vignetteOpacity = Curves.easeOut.transform(entranceValue);
        _layerPaint.color = particleColor.withValues(alpha: vignetteOpacity);
        canvas.saveLayer(
          Rect.fromLTWH(0, 0, size.width, size.height),
          _layerPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, size.height),
          _vignettePaint!,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChatBackgroundPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.vignetteColor != vignetteColor ||
        oldDelegate.particleColor != particleColor ||
        oldDelegate.particles != particles;
  }
}
