import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:aether/utils/haptic_helper.dart';
import 'package:aether/utils/nyx_prompts.dart';
import 'package:aether/widgets/bento_card.dart';

class OrbSection extends StatefulWidget {
  final ValueChanged<double> onTapInput;

  const OrbSection({super.key, required this.onTapInput});

  @override
  State<OrbSection> createState() => _OrbSectionState();
}

class _OrbSectionState extends State<OrbSection> with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _transitionController;
  late Listenable _orbRepaint;
  bool _isTransitioning = false;
  bool _isCtaPressed = false;
  ui.Image? _particleSprite;

  late final (String, String) _currentPrompt;

  @override
  void initState() {
    super.initState();
    _currentPrompt = randomNyxPrompt();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 90),
    )..repeat();

    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _orbRepaint = Listenable.merge([_controller, _transitionController]);
    _loadSprite();
  }

  Future<void> _loadSprite() async {
    try {
      final ByteData data = await rootBundle.load('assets/particle_glow.webp');
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
      );
      final ui.FrameInfo frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() {
        _particleSprite = frame.image;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _particleSprite = null;
      });
    }
  }

  @override
  void dispose() {
    _particleSprite?.dispose();
    _controller.dispose();
    _transitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: Column(
        children: [
          Text(
            'A IA Celestial',
            style: context.typography.h2.copyWith(
              fontSize: 13,
              color: context.colors.textSecondary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double orbSize = min(
                  constraints.maxWidth,
                  constraints.maxHeight,
                ).clamp(150.0, 300.0);
                final coreRadius = orbSize * 0.22;
                final baseParticles = CelestialOrbPainter.generateParticles(
                  coreRadius,
                  context.colors,
                );

                return Center(
                  child: Hero(
                    tag: 'celestial_orb',
                    child: Transform(
                      alignment: Alignment.center,

                      transform: Matrix4.identity()
                        ..rotateX(0.15)
                        ..rotateZ(-0.08),
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: CelestialOrbPainter.live(
                            animation: _controller,
                            transition: _transitionController,
                            repaint: _orbRepaint,
                            baseParticles: baseParticles,
                            colors: context.colors,
                            particleSprite: _particleSprite,
                          ),
                          size: Size(orbSize, orbSize),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _currentPrompt.$1,
            textAlign: TextAlign.center,
            style: context.typography.body.copyWith(
              fontStyle: FontStyle.italic,
              fontSize: 12.5,
              color: context.colors.textPrimary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTapDown: (_) {
              if (_isTransitioning) return;
              setState(() => _isCtaPressed = true);
            },
            onTapCancel: () {
              setState(() => _isCtaPressed = false);
            },
            onTap: () {
              if (_isTransitioning) return;
              setState(() => _isCtaPressed = false);
              HapticHelper.lightImpact();

              final capturedRotation = _controller.value;
              setState(() => _isTransitioning = true);
              _transitionController.forward();
              Future.delayed(const Duration(milliseconds: 150), () {
                widget.onTapInput(capturedRotation);
                Future.delayed(const Duration(milliseconds: 1000), () {
                  if (mounted) {
                    setState(() => _isTransitioning = false);
                    _transitionController.reset();
                  }
                });
              });
            },
            child: AnimatedScale(
              scale: _isCtaPressed ? 0.95 : 1.0,
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOutCubic,
              child: SizedBox(
                width: double.infinity,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _EtherealButtonPainter(
                      _controller,
                      context.colors,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        child: Text(
                          _currentPrompt.$2,
                          style: context.typography.h2.copyWith(
                            fontSize: 14,
                            color: context.colors.textPrimary.withValues(
                              alpha: 0.85,
                            ),
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ParticleBase {
  final double xRaw;
  final double yRaw;
  final double zRaw;
  final double baseSize;
  final double opacity;

  final Color drawColor;
  final Color? glowColor;

  ParticleBase({
    required this.xRaw,
    required this.yRaw,
    required this.zRaw,
    required Color color,
    required this.baseSize,
    required this.opacity,
  }) : drawColor = color.withValues(alpha: opacity),
       glowColor = opacity > 0.5
           ? color.withValues(alpha: opacity * 0.6)
           : null;
}

class CelestialOrbPainter extends CustomPainter {
  final Animation<double>? animation;
  final Animation<double>? transition;
  final double? animationValueOverride;
  final double? speedFactorOverride;
  final double beltTiltOffset;
  final double beltWobbleY;
  final double beltWobbleZ;
  final double beltExpansion;
  final List<ParticleBase> baseParticles;
  final ui.Image? particleSprite;

  final Animation<double>? _chatRotAnim;
  final Animation<double>? _chatThinkAnim;
  final Animation<double>? _chatMorphAnim;
  final Animation<double>? _chatModeAnim;

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _glowPaint = Paint()
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
  Paint _solidBase = Paint();
  final Paint _borderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..color = Colors.white.withValues(alpha: 0.1);
  final Paint _fluidPaint = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
  final Paint _outerGlowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 14.0
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
  final Paint _speedStreakPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _speedGlowPaint1 = Paint()..style = PaintingStyle.stroke;
  final Paint _speedGlowPaint2 = Paint()..style = PaintingStyle.stroke;

  Size? _lastSize;
  Path? _clipPath;
  Paint? _voidCorePaint;
  Paint? _reflectionPaint;

  final AppThemeColors colors;

  CelestialOrbPainter(
    this.animationValueOverride,
    this.baseParticles,
    this.colors, {
    double speedFactor = 0.0,
    this.beltTiltOffset = 0.0,
    this.beltWobbleY = 0.0,
    this.beltWobbleZ = 0.0,
    this.beltExpansion = 0.0,
    this.particleSprite,
  }) : animation = null,
       speedFactorOverride = speedFactor,
       transition = null,
       _chatRotAnim = null,
       _chatThinkAnim = null,
       _chatMorphAnim = null,
       _chatModeAnim = null,
       super();

  /// Chat-screen constructor: passes all four controllers directly so that
  /// paint() does all the math — zero AnimatedBuilder needed in the widget tree.
  CelestialOrbPainter.chat({
    required Animation<double> rotationAnimation,
    required Animation<double> thinkingAnimation,
    required Animation<double> morphAnimation,
    required Animation<double> chatModeAnimation,
    required Listenable repaint,
    required this.baseParticles,
    required this.colors,
    this.particleSprite,
  }) : _chatRotAnim = rotationAnimation,
       _chatThinkAnim = thinkingAnimation,
       _chatMorphAnim = morphAnimation,
       _chatModeAnim = chatModeAnimation,
       animation = null,
       transition = null,
       animationValueOverride = null,
       speedFactorOverride = null,
       beltTiltOffset = 0.0,
       beltWobbleY = 0.0,
       beltWobbleZ = 0.0,
       beltExpansion = 0.0,
       super(repaint: repaint);

  CelestialOrbPainter.live({
    required this.animation,
    required this.transition,
    required Listenable repaint,
    required this.baseParticles,
    required this.colors,
    this.beltTiltOffset = 0.0,
    this.beltWobbleY = 0.0,
    this.beltWobbleZ = 0.0,
    this.beltExpansion = 0.0,
    this.particleSprite,
  }) : animationValueOverride = null,
       speedFactorOverride = null,
       _chatRotAnim = null,
       _chatThinkAnim = null,
       _chatMorphAnim = null,
       _chatModeAnim = null,
       super(repaint: repaint);

  static List<ParticleBase> generateParticles(
    double coreRadius,
    AppThemeColors colors,
  ) {
    final Random random = Random(42);
    const int particleCount = 1200;
    final double orbitRadius = coreRadius * 1.65;
    final List<ParticleBase> particles = List.generate(particleCount, (i) {
      double theta;
      if (random.nextDouble() > 0.4) {
        final u1 = random.nextDouble();
        final u2 = random.nextDouble();
        final z0 = sqrt(-2.0 * log(max(u1, 0.00001))) * cos(2.0 * pi * u2);
        theta = pi + (z0 * 0.6);
      } else {
        theta = random.nextDouble() * pi * 2;
      }

      final xBase = orbitRadius * cos(theta);
      final yBase = orbitRadius * sin(theta);

      final spreadU1 = random.nextDouble();
      final spreadU2 = random.nextDouble();
      final spreadZ =
          sqrt(-2.0 * log(max(spreadU1, 0.00001))) * cos(2.0 * pi * spreadU2);
      double spreadDist = spreadZ * (coreRadius * 1.1);

      final maxInwardSpread = (orbitRadius - coreRadius) * 0.8;
      if (spreadDist < -maxInwardSpread) {
        spreadDist = -maxInwardSpread + (random.nextDouble() * 5);
      }

      double xRaw = xBase + (spreadDist * cos(theta));
      double yRaw = yBase + (spreadDist * sin(theta));

      final distFromCenter = sqrt(xRaw * xRaw + yRaw * yRaw);
      final maxAllowed = orbitRadius * 2.2;
      if (distFromCenter > maxAllowed) {
        final scale = maxAllowed / distFromCenter;
        xRaw *= scale;
        yRaw *= scale;
      }

      double baseThickness = coreRadius * 0.09;
      if (spreadDist < 0) {
        final inwardRatio = (spreadDist.abs() / maxInwardSpread).clamp(
          0.0,
          1.0,
        );
        baseThickness += inwardRatio * (coreRadius * 0.22);
      }

      final zU1 = random.nextDouble();
      final zU2 = random.nextDouble();
      final zGaussian =
          sqrt(-2.0 * log(max(zU1, 0.00001))) * cos(2.0 * pi * zU2);
      final zRaw = zGaussian * baseThickness;

      Color pColor = xRaw < 0 ? colors.accentPrimary : colors.accentSecondary;
      if (random.nextDouble() > 0.8) pColor = Colors.white;

      final isStar = random.nextDouble() > 0.7;
      final opacity = isStar
          ? random.nextDouble() * 0.7 + 0.3
          : random.nextDouble() * 0.3 + 0.1;
      final sizeMult = isStar ? 1.5 : 2.5;
      final baseSize = max(0.5, random.nextDouble() * sizeMult);

      return ParticleBase(
        xRaw: xRaw,
        yRaw: yRaw,
        zRaw: zRaw,
        color: pColor,
        baseSize: baseSize,
        opacity: opacity,
      );
    });
    return particles;
  }

  /// Rebuild size-dependent caches when canvas size changes.
  void _rebuildSizeCaches(Size size, Offset center, double coreRadius) {
    _lastSize = size;
    _solidBase = Paint()..color = colors.background;

    _clipPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: coreRadius - 2.0));

    final coreRect = Rect.fromCircle(center: center, radius: coreRadius);

    _voidCorePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          colors.background,
          colors.background.withValues(alpha: 0.8),
          Colors.transparent,
        ],
        stops: const [0.0, 0.7, 1.0],
      ).createShader(coreRect);

    _reflectionPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white.withValues(alpha: 0.08), Colors.transparent],
        stops: const [0.0, 0.4],
      ).createShader(coreRect);

    _outerGlowPaint.shader = LinearGradient(
      colors: [
        colors.accentPrimary.withValues(alpha: 0.5),
        colors.accentSecondary.withValues(alpha: 0.5),
      ],
    ).createShader(coreRect);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double animationValue;
    final double speedFactor;
    final double effectiveBeltExpansion;
    if (_chatRotAnim != null) {
      final rotVal = _chatRotAnim.value;
      final tv = Curves.easeInOut.transform(_chatThinkAnim!.value);
      final glowPulse = tv > 0.01 ? (sin(rotVal * pi * 8) + 1.0) / 2.0 : 0.0;
      final morphSpeed = sin(_chatMorphAnim!.value * pi);
      final chatSpeedMult =
          1.0 + (Curves.easeInOutCubic.transform(_chatModeAnim!.value) * 0.15);
      final thinkingSpeedMult = 1.0 + (tv * 0.20);
      animationValue = rotVal * chatSpeedMult * thinkingSpeedMult;
      speedFactor = (morphSpeed * 0.7) + (tv * glowPulse * 0.6);
      effectiveBeltExpansion = tv * 0.08;
    } else {
      animationValue = animation?.value ?? animationValueOverride ?? 0.0;
      speedFactor = transition?.value ?? speedFactorOverride ?? 0.0;
      effectiveBeltExpansion = beltExpansion;
    }

    final cx = size.width / 2;
    final cy = size.height / 2;
    final center = Offset(cx, cy);
    final coreRadius = size.height * 0.22;

    if (_lastSize != size) {
      _rebuildSizeCaches(size, center, coreRadius);
    }

    final yWobble = sin(animationValue * pi * 4) * 0.15;

    final Matrix4 matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(1.3 + beltTiltOffset)
      ..rotateZ(0.25 + beltWobbleZ)
      ..rotateY(yWobble + beltWobbleY)
      ..rotateZ(animationValue * pi * -2);

    final s = matrix.storage;
    final double m00 = s[0], m10 = s[1], m20 = s[2];
    final double m01 = s[4], m11 = s[5], m21 = s[6];
    final double m02 = s[8], m12 = s[9], m22 = s[10];

    final sprite = particleSprite;
    final expand = 1.0 + effectiveBeltExpansion;
    final bool useAtlas = sprite != null;

    Float32List? transformsBack;
    Float32List? rectsBack;
    Int32List? colorsBack;
    Float32List? transformsFront;
    Float32List? rectsFront;
    Int32List? colorsFront;
    int backIndex = 0;
    int frontIndex = 0;

    final int pCount = baseParticles.length;
    double spriteW = 0;
    double spriteH = 0;
    double halfW = 0;
    double halfH = 0;

    if (useAtlas) {
      transformsBack = Float32List(pCount * 4);
      rectsBack = Float32List(pCount * 4);
      colorsBack = Int32List(pCount);

      transformsFront = Float32List(pCount * 4);
      rectsFront = Float32List(pCount * 4);
      colorsFront = Int32List(pCount);

      spriteW = sprite.width.toDouble();
      spriteH = sprite.height.toDouble();
      halfW = spriteW / 2;
      halfH = spriteH / 2;
    }

    for (int i = 0; i < pCount; i++) {
      final b = baseParticles[i];
      final ex = b.xRaw * expand;
      final ey = b.yRaw * expand;
      final pz = ex * m20 + ey * m21 + b.zRaw * m22;
      if (pz <= 0) continue;

      final sc = 1.0 / (1.0 + pz * 0.001);
      final px = (ex * m00 + ey * m01 + b.zRaw * m02) * sc;
      final py = (ex * m10 + ey * m11 + b.zRaw * m12) * sc;

      if (useAtlas) {
        final drawSize = b.baseSize * sc;
        final scale = (drawSize * 3) / spriteW;
        final id = backIndex * 4;

        transformsBack![id + 0] = scale;
        transformsBack[id + 1] = 0.0;
        transformsBack[id + 2] = (cx + px) - (halfW * scale);
        transformsBack[id + 3] = (cy + py) - (halfH * scale);

        rectsBack![id + 0] = 0.0;
        rectsBack[id + 1] = 0.0;
        rectsBack[id + 2] = spriteW;
        rectsBack[id + 3] = spriteH;

        colorsBack![backIndex] = b.drawColor.toARGB32();
        backIndex++;
      } else {
        _fillPaint.color = b.drawColor;
        canvas.drawCircle(
          Offset(cx + px, cy + py),
          b.baseSize * sc,
          _fillPaint,
        );
      }
    }

    if (useAtlas && backIndex > 0) {
      canvas.drawRawAtlas(
        sprite,
        Float32List.sublistView(transformsBack!, 0, backIndex * 4),
        Float32List.sublistView(rectsBack!, 0, backIndex * 4),
        Int32List.sublistView(colorsBack!, 0, backIndex),
        BlendMode.modulate,
        null,
        _fillPaint,
      );
    }

    canvas.drawCircle(center, coreRadius, _solidBase);
    canvas.drawCircle(center, coreRadius, _outerGlowPaint);
    canvas.drawCircle(center, coreRadius, _borderPaint);

    canvas.save();
    canvas.clipPath(_clipPath!);

    final angle = animationValue * pi * 2;
    final plasmaOffset = coreRadius * 0.8;
    final coreRect1 = Rect.fromCircle(
      center:
          center + Offset(sin(angle) * plasmaOffset, cos(angle) * plasmaOffset),
      radius: coreRadius,
    );
    _fluidPaint.shader = RadialGradient(
      colors: [
        colors.accentSecondary.withValues(alpha: 0.8),
        Colors.transparent,
      ],
    ).createShader(coreRect1);
    canvas.drawCircle(coreRect1.center, coreRadius, _fluidPaint);

    final coreRect2 = Rect.fromCircle(
      center:
          center +
          Offset(cos(-angle) * plasmaOffset, sin(-angle) * plasmaOffset),
      radius: coreRadius,
    );
    _fluidPaint.shader = RadialGradient(
      colors: [colors.accentPrimary.withValues(alpha: 0.8), Colors.transparent],
    ).createShader(coreRect2);
    canvas.drawCircle(coreRect2.center, coreRadius, _fluidPaint);

    canvas.restore();

    canvas.drawCircle(center, coreRadius, _voidCorePaint!);
    canvas.drawCircle(center, coreRadius, _reflectionPaint!);

    if (speedFactor > 0.01) {
      _speedGlowPaint1
        ..strokeWidth = 8.0 + (speedFactor * 16.0)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          6.0 + (speedFactor * 12.0),
        )
        ..color = colors.accentPrimary.withValues(alpha: speedFactor * 0.35);
      canvas.drawCircle(center, coreRadius * 1.1, _speedGlowPaint1);

      _speedGlowPaint2
        ..strokeWidth = 4.0 + (speedFactor * 10.0)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          4.0 + (speedFactor * 9.0),
        )
        ..color = colors.accentSecondary.withValues(alpha: speedFactor * 0.25);
      canvas.drawCircle(center, coreRadius * 1.25, _speedGlowPaint2);
    }

    final streakLen = speedFactor * 8.0;

    for (int i = 0; i < pCount; i++) {
      final b = baseParticles[i];
      final ex = b.xRaw * expand;
      final ey = b.yRaw * expand;
      final pz = ex * m20 + ey * m21 + b.zRaw * m22;
      if (pz > 0) continue;

      final sc = 1.0 / (1.0 + pz * 0.001);
      final px = (ex * m00 + ey * m01 + b.zRaw * m02) * sc;
      final py = (ex * m10 + ey * m11 + b.zRaw * m12) * sc;

      if (useAtlas) {
        final drawSize = b.baseSize * sc;
        final scale = (drawSize * 3) / spriteW;
        final id = frontIndex * 4;

        transformsFront![id + 0] = scale;
        transformsFront[id + 1] = 0.0;
        transformsFront[id + 2] = (cx + px) - (halfW * scale);
        transformsFront[id + 3] = (cy + py) - (halfH * scale);

        rectsFront![id + 0] = 0.0;
        rectsFront[id + 1] = 0.0;
        rectsFront[id + 2] = spriteW;
        rectsFront[id + 3] = spriteH;

        colorsFront![frontIndex] = (b.glowColor ?? b.drawColor).toARGB32();
        frontIndex++;
        continue;
      }

      final pos = Offset(cx + px, cy + py);
      final drawSize = b.baseSize * sc;

      if (b.glowColor != null) {
        _glowPaint.color = b.glowColor!;
        canvas.drawCircle(pos, drawSize * 2, _glowPaint);
      }

      _fillPaint.color = b.drawColor;
      canvas.drawCircle(pos, drawSize, _fillPaint);

      if (streakLen > 0.5 && b.opacity > 0.3) {
        final dx = px;
        final dy = py;
        final dist = sqrt(dx * dx + dy * dy);
        if (dist > 1.0) {
          final tx = (-dy / dist) * streakLen * drawSize;
          final ty = (dx / dist) * streakLen * drawSize;
          _speedStreakPaint
            ..strokeWidth = drawSize * 0.6
            ..color = b.drawColor;
          canvas.drawLine(
            pos,
            Offset(pos.dx + tx, pos.dy + ty),
            _speedStreakPaint,
          );
        }
      }
    }

    if (useAtlas && frontIndex > 0) {
      canvas.drawRawAtlas(
        sprite,
        Float32List.sublistView(transformsFront!, 0, frontIndex * 4),
        Float32List.sublistView(rectsFront!, 0, frontIndex * 4),
        Int32List.sublistView(colorsFront!, 0, frontIndex),
        BlendMode.modulate,
        null,
        _fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CelestialOrbPainter oldDelegate) {
    if (_chatRotAnim != null) {
      return oldDelegate.colors != colors ||
          oldDelegate.particleSprite != particleSprite ||
          !identical(oldDelegate.baseParticles, baseParticles);
    }
    return oldDelegate.animationValueOverride != animationValueOverride ||
        oldDelegate.speedFactorOverride != speedFactorOverride ||
        oldDelegate.beltTiltOffset != beltTiltOffset ||
        oldDelegate.beltWobbleY != beltWobbleY ||
        oldDelegate.beltWobbleZ != beltWobbleZ ||
        oldDelegate.beltExpansion != beltExpansion ||
        oldDelegate.colors != colors ||
        oldDelegate.particleSprite != particleSprite ||
        !identical(oldDelegate.baseParticles, baseParticles);
  }
}

class _EtherealButtonPainter extends CustomPainter {
  final AnimationController controller;
  final AppThemeColors colors;

  final Paint _goldGlow = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
  final Paint _cyanGlow = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
  final Paint _fillPaint = Paint();
  final Paint _borderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  Size? _cachedSize;
  Shader? _cachedFillShader;
  late final List<Color> _fillColors = [
    colors.accentPrimary.withValues(alpha: 0.20),
    colors.bentoBackground.withValues(alpha: 0.55),
    colors.bentoBackground.withValues(alpha: 0.55),
    colors.accentSecondary.withValues(alpha: 0.20),
  ];

  _EtherealButtonPainter(this.controller, this.colors)
    : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final animationValue = controller.value;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24));
    final breath = sin(animationValue * pi * 4);
    final sweepAngle = animationValue * pi * 2;

    _goldGlow.color = colors.accentPrimary.withValues(
      alpha: 0.30 + breath * 0.08,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-10, rect.top - 4, size.width * 0.55, size.height + 8),
        const Radius.circular(36),
      ),
      _goldGlow,
    );

    _cyanGlow.color = colors.accentSecondary.withValues(
      alpha: 0.25 + breath * 0.06,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.45,
          rect.top - 4,
          size.width * 0.65,
          size.height + 8,
        ),
        const Radius.circular(36),
      ),
      _cyanGlow,
    );

    if (_cachedSize != size) {
      _cachedSize = size;
      _cachedFillShader = LinearGradient(
        colors: _fillColors,
        stops: const [0.0, 0.3, 0.7, 1.0],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(rect);
    }
    _fillPaint.shader = _cachedFillShader;
    canvas.drawRRect(rrect, _fillPaint);

    final breathAlpha = 0.5 + breath * 0.15;
    _borderPaint.shader = SweepGradient(
      center: Alignment.center,
      startAngle: sweepAngle,
      endAngle: sweepAngle + pi * 2,
      colors: [
        colors.accentPrimary.withValues(alpha: breathAlpha),
        Colors.white.withValues(alpha: 0.06),
        colors.accentSecondary.withValues(alpha: breathAlpha),
        Colors.white.withValues(alpha: 0.06),
        colors.accentPrimary.withValues(alpha: breathAlpha),
      ],
    ).createShader(rect);
    canvas.drawRRect(rrect, _borderPaint);
  }

  @override
  bool shouldRepaint(covariant _EtherealButtonPainter oldDelegate) {
    return false;
  }
}
