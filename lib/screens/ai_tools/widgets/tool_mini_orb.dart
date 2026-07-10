import 'dart:math';
import 'package:flutter/material.dart';
import 'package:aether/utils/app_theme_extensions.dart';

class ToolMiniOrb extends StatefulWidget {
  final String cosmicIdentity;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isThinking;
  final bool isChatActive;

  const ToolMiniOrb({
    super.key,
    required this.cosmicIdentity,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isThinking,
    this.isChatActive = false,
  });

  @override
  State<ToolMiniOrb> createState() => _ToolMiniOrbState();
}

class _ToolMiniOrbState extends State<ToolMiniOrb>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _chatController;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _chatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    if (widget.isChatActive) {
      _chatController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant ToolMiniOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isChatActive && !oldWidget.isChatActive) {
      _chatController.animateTo(
        1.0,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOut,
      );
    } else if (!widget.isChatActive && oldWidget.isChatActive) {
      _chatController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeIn,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 28,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ToolMiniOrbPainter(
            animation: _controller,
            chatAnimation: _chatController,
            cosmicIdentity: widget.cosmicIdentity,
            primaryColor: widget.primaryColor,
            secondaryColor: widget.secondaryColor,
            voidColor: context.colors.vignetteDark,
            particleColor: context.colors.particleColor,
            isThinking: widget.isThinking,
            isChatActive: widget.isChatActive,
          ),
        ),
      ),
    );
  }
}

class _ToolMiniOrbPainter extends CustomPainter {
  final Animation<double> animation;
  final Animation<double> chatAnimation;
  final String cosmicIdentity;
  final Color primaryColor;
  final Color secondaryColor;
  final Color voidColor;
  final Color particleColor;
  final bool isThinking;
  final bool isChatActive;

  final Paint _glowPaint = Paint()..style = PaintingStyle.fill;
  final Paint _voidPaint = Paint()
    ..color = Colors.transparent
    ..style = PaintingStyle.fill;
  final Paint _ringPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  final Paint _particlePaint = Paint()..style = PaintingStyle.fill;

  _ToolMiniOrbPainter({
    required this.animation,
    required this.chatAnimation,
    required this.cosmicIdentity,
    required this.primaryColor,
    required this.secondaryColor,
    required this.voidColor,
    required this.particleColor,
    required this.isThinking,
    required this.isChatActive,
  }) : super(repaint: Listenable.merge([animation, chatAnimation]));

  @override
  void paint(Canvas canvas, Size size) {
    final animValue = animation.value;
    final chatValue = chatAnimation.value;

    final globalOpacity = 1.0 - (chatValue * 0.30);

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    switch (cosmicIdentity) {
      case 'solar_corona':
        _paintSolarCorona(canvas, center, radius, animValue, globalOpacity);
        break;
      case 'lunar_nebula':
        _paintLunarNebula(canvas, center, radius, animValue, globalOpacity);
        break;
      case 'marble_cosmos':
        _paintMarbleCosmos(canvas, center, radius, animValue, globalOpacity);
        break;
      case 'quantum_field':
        _paintQuantumField(canvas, center, radius, animValue, globalOpacity);
        break;
      case 'aurora_borealis':
        _paintAuroraBorealis(canvas, center, radius, animValue, globalOpacity);
        break;
      default:
        _paintSolarCorona(canvas, center, radius, animValue, globalOpacity);
        break;
    }
  }

  void _paintSolarCorona(
    Canvas canvas,
    Offset center,
    double radius,
    double animValue,
    double globalOpacity,
  ) {
    final coreRadius = radius * 0.60;
    final pulse = sin(animValue * pi * 4) * 0.5 + 0.5;
    final glowSpread = radius * (1.3 + pulse * 0.2);

    _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
    _glowPaint.color = primaryColor.withValues(
      alpha: (0.4 + pulse * 0.2) * globalOpacity,
    );
    canvas.drawCircle(center, glowSpread, _glowPaint);

    _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    _glowPaint.color = secondaryColor.withValues(
      alpha: (0.6 + pulse * 0.2) * globalOpacity,
    );
    canvas.drawCircle(center, radius * 0.9, _glowPaint);

    _glowPaint.maskFilter = null; // Clear mask filter for core/ring/particles
    _voidPaint.color = voidColor.withValues(alpha: globalOpacity);
    canvas.drawCircle(center, coreRadius, _voidPaint);

    _ringPaint.color = primaryColor.withValues(alpha: 0.9 * globalOpacity);
    _ringPaint.strokeWidth = 1.2;
    canvas.drawCircle(center, coreRadius, _ringPaint);

    final particleCount = 5;
    _particlePaint.color = secondaryColor.withValues(
      alpha: 1.0 * globalOpacity,
    );
    final speedMult = isThinking ? 6.0 : 2.0;
    for (int i = 0; i < particleCount; i++) {
      final angle = animValue * pi * speedMult + (i * 2 * pi / particleCount);
      final dist = radius * (0.95 + sin(animValue * pi * 8 + i) * 0.05);
      final offset = Offset(cos(angle) * dist, sin(angle) * dist);

      _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
      _glowPaint.color = secondaryColor.withValues(alpha: 0.8 * globalOpacity);
      canvas.drawCircle(center + offset, 2.5, _glowPaint);

      _glowPaint.maskFilter = null;
      canvas.drawCircle(center + offset, 1.2, _particlePaint);
    }
  }

  void _paintLunarNebula(
    Canvas canvas,
    Offset center,
    double radius,
    double animValue,
    double globalOpacity,
  ) {
    final coreRadius = radius * 0.58;
    final pulse = sin(animValue * pi * 3) * 0.5 + 0.5;

    _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
    _glowPaint.color = secondaryColor.withValues(
      alpha: (0.3 + pulse * 0.15) * globalOpacity,
    );
    canvas.drawCircle(
      center + Offset(radius * 0.2, -radius * 0.2),
      radius * 1.2,
      _glowPaint,
    );

    _glowPaint.color = primaryColor.withValues(
      alpha: (0.4 + pulse * 0.2) * globalOpacity,
    );
    canvas.drawCircle(center, radius * 1.1, _glowPaint);

    _glowPaint.maskFilter = null;
    _voidPaint.color = voidColor.withValues(alpha: globalOpacity);
    canvas.drawCircle(center, coreRadius, _voidPaint);

    _ringPaint.color = particleColor.withValues(alpha: 0.7 * globalOpacity);
    _ringPaint.strokeWidth = 0.8;
    canvas.drawCircle(center, coreRadius, _ringPaint);

    _ringPaint.color = secondaryColor.withValues(alpha: 0.5 * globalOpacity);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: coreRadius - 1),
      -pi / 4,
      pi,
      false,
      _ringPaint,
    );

    final particleCount = 3;
    final speedMult = isThinking ? 5.0 : 1.5;
    _particlePaint.color = particleColor.withValues(alpha: 1.0 * globalOpacity);
    for (int i = 0; i < particleCount; i++) {
      final angle = animValue * pi * speedMult + (i * 2 * pi / particleCount);
      final dist = radius * 1.05;
      final offset = Offset(cos(angle) * dist, sin(angle) * dist);

      _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
      _glowPaint.color = particleColor.withValues(alpha: 0.6 * globalOpacity);
      canvas.drawCircle(center + offset, 2.0, _glowPaint);

      _glowPaint.maskFilter = null;
      canvas.drawCircle(center + offset, 1.0, _particlePaint);
    }
  }

  void _paintMarbleCosmos(
    Canvas canvas,
    Offset center,
    double radius,
    double animValue,
    double globalOpacity,
  ) {
    final coreRadius = radius * 0.62;
    final pulse = sin(animValue * pi * 5) * 0.5 + 0.5;

    _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);
    _glowPaint.color = primaryColor.withValues(
      alpha: (0.5 + pulse * 0.3) * globalOpacity,
    );
    canvas.drawCircle(center, radius * 1.3, _glowPaint);

    _glowPaint.maskFilter = null;
    _voidPaint.color = voidColor.withValues(alpha: globalOpacity);
    canvas.drawCircle(center, coreRadius, _voidPaint);

    _ringPaint.strokeWidth = 1.5;
    _ringPaint.color = primaryColor.withValues(alpha: 0.8 * globalOpacity);
    canvas.drawCircle(center, coreRadius, _ringPaint);

    _ringPaint.strokeWidth = 0.5;
    _ringPaint.color = secondaryColor.withValues(alpha: 0.6 * globalOpacity);
    canvas.drawCircle(center, coreRadius + 2.5, _ringPaint);

    final speedMult = isThinking ? 4.0 : 1.0;
    _particlePaint.color = secondaryColor.withValues(alpha: globalOpacity);
    for (int i = 0; i < 4; i++) {
      final angle = animValue * pi * speedMult + (i * pi / 2);
      final dist = radius * 0.95;
      final offset = Offset(cos(angle) * dist, sin(angle) * dist);

      _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
      _glowPaint.color = secondaryColor.withValues(alpha: 0.8 * globalOpacity);
      canvas.drawCircle(center + offset, 2.5, _glowPaint);

      _glowPaint.maskFilter = null;
      canvas.drawCircle(center + offset, 1.2, _particlePaint);

      final trailAngle = angle - 0.3;
      final trailOffset = Offset(
        cos(trailAngle) * dist,
        sin(trailAngle) * dist,
      );
      canvas.drawCircle(center + trailOffset, 0.6, _particlePaint);
    }
  }

  void _paintQuantumField(
    Canvas canvas,
    Offset center,
    double radius,
    double animValue,
    double globalOpacity,
  ) {
    final coreRadius = radius * 0.55;
    final pulse = sin(animValue * pi * 8) * 0.5 + 0.5;

    _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
    _glowPaint.color = secondaryColor.withValues(
      alpha: (0.4 + pulse * 0.3) * globalOpacity,
    );
    canvas.drawCircle(center, radius * 1.4, _glowPaint);

    _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    _glowPaint.color = primaryColor.withValues(
      alpha: (0.5 + pulse * 0.2) * globalOpacity,
    );
    canvas.drawCircle(center, radius * 1.1, _glowPaint);

    _glowPaint.maskFilter = null;
    _voidPaint.color = voidColor.withValues(alpha: globalOpacity);
    canvas.drawCircle(center, coreRadius, _voidPaint);

    _ringPaint.strokeWidth = 1.0;
    _ringPaint.color = particleColor.withValues(alpha: 0.9 * globalOpacity);
    canvas.drawCircle(center, coreRadius, _ringPaint);

    _ringPaint.strokeWidth = 0.5;
    _ringPaint.color = primaryColor.withValues(alpha: 0.5 * globalOpacity);
    canvas.drawCircle(center, coreRadius * 0.8, _ringPaint);

    final speedMult1 = isThinking ? 7.0 : 2.5;
    final speedMult2 = isThinking ? -6.0 : -2.0;

    for (int i = 0; i < 3; i++) {
      final angle1 = animValue * pi * speedMult1 + (i * 2 * pi / 3);
      final dist1 = radius * 1.05;
      final offset1 = Offset(cos(angle1) * dist1, sin(angle1) * dist1);

      _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
      _glowPaint.color = primaryColor.withValues(alpha: 0.8 * globalOpacity);
      canvas.drawCircle(center + offset1, 2.0, _glowPaint);

      _glowPaint.maskFilter = null;
      _particlePaint.color = particleColor.withValues(alpha: globalOpacity);
      canvas.drawCircle(center + offset1, 1.0, _particlePaint);

      final angle2 = animValue * pi * speedMult2 + (i * 2 * pi / 3);
      final dist2 = radius * 0.85;
      final offset2 = Offset(cos(angle2) * dist2, sin(angle2) * dist2);

      _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
      _glowPaint.color = secondaryColor.withValues(alpha: 0.8 * globalOpacity);
      canvas.drawCircle(center + offset2, 1.5, _glowPaint);

      _glowPaint.maskFilter = null;
      _particlePaint.color = secondaryColor.withValues(alpha: globalOpacity);
      canvas.drawCircle(center + offset2, 0.8, _particlePaint);
    }
  }

  void _paintAuroraBorealis(
    Canvas canvas,
    Offset center,
    double radius,
    double animValue,
    double globalOpacity,
  ) {
    final coreRadius = radius * 0.60;
    final pulse = sin(animValue * pi * 3) * 0.5 + 0.5;

    _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
    final yOffset1 = sin(animValue * pi * 2) * radius * 0.3;
    final yOffset2 = cos(animValue * pi * 3) * radius * 0.2;

    _glowPaint.color = primaryColor.withValues(
      alpha: (0.3 + pulse * 0.2) * globalOpacity,
    );
    canvas.drawCircle(center + Offset(0, yOffset1), radius * 1.3, _glowPaint);

    _glowPaint.color = secondaryColor.withValues(
      alpha: (0.4 + pulse * 0.2) * globalOpacity,
    );
    canvas.drawCircle(center + Offset(0, yOffset2), radius * 1.1, _glowPaint);

    _glowPaint.maskFilter = null;
    _voidPaint.color = voidColor.withValues(alpha: globalOpacity);
    canvas.drawCircle(center, coreRadius, _voidPaint);

    _ringPaint.strokeWidth = 1.2;
    _ringPaint.color = primaryColor.withValues(alpha: 0.8 * globalOpacity);
    canvas.drawCircle(center, coreRadius, _ringPaint);

    _ringPaint.strokeWidth = 1.0;
    _ringPaint.color = secondaryColor.withValues(alpha: 0.6 * globalOpacity);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: coreRadius),
      -pi,
      pi,
      false,
      _ringPaint,
    );

    final speedMult = isThinking ? 5.0 : 1.5;
    final pCount = isThinking ? 4 : 2;

    for (int i = 0; i < pCount; i++) {
      final angle = animValue * pi * speedMult + (i * 2 * pi / pCount);
      final dist = radius * (1.0 + sin(angle * 2) * 0.1);
      final offset = Offset(cos(angle) * dist, sin(angle) * dist);

      _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      _glowPaint.color = particleColor.withValues(alpha: 0.7 * globalOpacity);
      canvas.drawCircle(center + offset, 3.0, _glowPaint);

      _glowPaint.maskFilter = null;
      _particlePaint.color = particleColor.withValues(alpha: globalOpacity);
      canvas.drawCircle(center + offset, 1.2, _particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ToolMiniOrbPainter old) {
    return old.isThinking != isThinking ||
        old.isChatActive != isChatActive ||
        old.cosmicIdentity != cosmicIdentity ||
        old.primaryColor != primaryColor ||
        old.secondaryColor != secondaryColor ||
        old.voidColor != voidColor ||
        old.particleColor != particleColor;
  }
}
