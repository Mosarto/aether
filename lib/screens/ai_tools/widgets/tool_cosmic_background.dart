import 'dart:math';
import 'package:flutter/material.dart';
import 'package:aether/utils/app_theme_extensions.dart';

class ToolCosmicBackground extends StatefulWidget {
  final String cosmicIdentity;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isThinking;
  final bool isChatActive;

  const ToolCosmicBackground({
    super.key,
    required this.cosmicIdentity,
    required this.primaryColor,
    required this.secondaryColor,
    this.isThinking = false,
    this.isChatActive = false,
  });

  @override
  State<ToolCosmicBackground> createState() => _ToolCosmicBackgroundState();
}

class _ToolCosmicBackgroundState extends State<ToolCosmicBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _entranceController;
  late AnimationController _thinkingController;
  late AnimationController _chatController;
  late Animation<double> _entranceCurve;
  List<_CosmicParticle>? _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 120),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _entranceCurve = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _thinkingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _chatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _entranceController.forward(from: 0.0);

    if (widget.isThinking) {
      _thinkingController.value = 1.0;
    }
    if (widget.isChatActive) {
      _chatController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant ToolCosmicBackground oldWidget) {
    if (widget.cosmicIdentity != oldWidget.cosmicIdentity ||
        widget.primaryColor != oldWidget.primaryColor ||
        widget.secondaryColor != oldWidget.secondaryColor) {
      _particles = null;
    }

    if (widget.isThinking && !oldWidget.isThinking) {
      _thinkingController.animateTo(
        1.0,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOut,
      );
    } else if (!widget.isThinking && oldWidget.isThinking) {
      _thinkingController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeIn,
      );
    }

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

    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _controller.dispose();
    _entranceController.dispose();
    _thinkingController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_particles == null || _particles!.isEmpty) {
          _particles = _generateParticles(constraints.biggest);
        }

        return RepaintBoundary(
          child: CustomPaint(
            painter: _ToolCosmicPainter(
              mainController: _controller,
              entranceController: _entranceController,
              thinkingController: _thinkingController,
              chatController: _chatController,
              entranceCurve: _entranceCurve,
              particles: _particles!,
              cosmicIdentity: widget.cosmicIdentity,
              primaryColor: widget.primaryColor,
              secondaryColor: widget.secondaryColor,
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

  List<_CosmicParticle> _generateParticles(Size size) {
    switch (widget.cosmicIdentity) {
      case 'solar_corona':
        return _generateSolarCorona(size);
      case 'lunar_nebula':
        return _generateLunarNebula(size);
      case 'marble_cosmos':
        return _generateMarbleCosmos(size);
      case 'quantum_field':
        return _generateQuantumField(size);
      case 'aurora_borealis':
        return _generateAuroraBorealis(size);
      default:
        return _generateLunarNebula(size);
    }
  }

  double _randomGauss(Random rand) {
    double u = 1.0 - rand.nextDouble();
    double v = rand.nextDouble();
    return sqrt(-2.0 * log(u)) * cos(2.0 * pi * v);
  }

  List<_CosmicParticle> _generateSolarCorona(Size size) {
    final rand = Random(42);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final minDim = min(size.width, size.height);
    final coreRadius = 0.17 * minDim;
    final particles = <_CosmicParticle>[];

    void addGroup(
      int count,
      double minSize,
      double maxSize,
      double minAlpha,
      double maxAlpha,
      bool isHero,
      int group,
    ) {
      for (int i = 0; i < count; i++) {
        final angle = rand.nextDouble() * pi * 2;
        final spread = coreRadius + (_randomGauss(rand).abs() * minDim * 0.4);
        particles.add(
          _CosmicParticle(
            xRaw: cx + cos(angle) * spread,
            yRaw: cy + sin(angle) * spread,
            zRaw: rand.nextDouble() * 2.0 - 1.0,
            baseSize: minSize + rand.nextDouble() * (maxSize - minSize),
            opacity: minAlpha + rand.nextDouble() * (maxAlpha - minAlpha),
            color: _pickWeightedColor(
              rand,
              widget.primaryColor,
              widget.secondaryColor,
              tertiaryColor: context.colors.particleColor,
              primaryWeight: 0.6,
              secondaryWeight: 0.3,
            ),
            isHero: isHero,
            group: group,
            orbitPhase: rand.nextDouble(),
            twinkleCycles: rand.nextInt(4) + 2,
          ),
        );
      }
    }

    addGroup(18, 1.8, 2.8, 0.55, 0.85, true, 0); // Hero
    addGroup(36, 0.6, 1.2, 0.10, 0.28, false, 1); // Dust
    addGroup(18, 0.8, 1.6, 0.18, 0.42, false, 2); // Flares

    return particles;
  }

  List<_CosmicParticle> _generateLunarNebula(Size size) {
    final rand = Random(42);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final particles = <_CosmicParticle>[];

    void addGroup(
      int count,
      double minSize,
      double maxSize,
      double minAlpha,
      double maxAlpha,
      bool isHero,
      int group,
    ) {
      for (int i = 0; i < count; i++) {
        particles.add(
          _CosmicParticle(
            xRaw: cx + (rand.nextDouble() * size.width - cx) * 1.5,
            yRaw: cy + (rand.nextDouble() * size.height - cy) * 1.5,
            zRaw: rand.nextDouble() * 2.0 - 1.0,
            baseSize: minSize + rand.nextDouble() * (maxSize - minSize),
            opacity: minAlpha + rand.nextDouble() * (maxAlpha - minAlpha),
            color: _pickWeightedColor(
              rand,
              widget.primaryColor,
              widget.secondaryColor,
              tertiaryColor: context.colors.particleColor,
              primaryWeight: 0.4,
              secondaryWeight: 0.4,
            ),
            isHero: isHero,
            group: group,
            orbitPhase: rand.nextDouble(),
            twinkleCycles: rand.nextInt(5) + 2,
          ),
        );
      }
    }

    addGroup(12, 1.8, 2.6, 0.50, 0.85, true, 0); // Stars
    addGroup(32, 0.8, 1.4, 0.10, 0.22, false, 1); // Dust
    addGroup(24, 1.0, 1.8, 0.16, 0.30, false, 2); // Mist

    return particles;
  }

  List<_CosmicParticle> _generateMarbleCosmos(Size size) {
    final rand = Random(42);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final particles = <_CosmicParticle>[];

    void addGroup(
      int count,
      double minSize,
      double maxSize,
      double minAlpha,
      double maxAlpha,
      bool isHero,
      int group,
    ) {
      for (int i = 0; i < count; i++) {
        particles.add(
          _CosmicParticle(
            xRaw: cx + (rand.nextDouble() * size.width - cx) * 1.2,
            yRaw: cy + (rand.nextDouble() * size.height - cy) * 1.2,
            zRaw: rand.nextDouble() * 2.0 - 1.0,
            baseSize: minSize + rand.nextDouble() * (maxSize - minSize),
            opacity: minAlpha + rand.nextDouble() * (maxAlpha - minAlpha),
            color: _pickWeightedColor(
              rand,
              widget.primaryColor,
              widget.secondaryColor,
              tertiaryColor: context.colors.particleColor,
              primaryWeight: 0.5,
              secondaryWeight: 0.3,
            ),
            isHero: isHero,
            group: group,
            orbitPhase: rand.nextDouble(),
            twinkleCycles: rand.nextInt(6) + 3,
          ),
        );
      }
    }

    addGroup(10, 2.6, 3.8, 0.70, 0.95, true, 0); // Anchors
    addGroup(18, 1.4, 2.2, 0.35, 0.55, false, 1); // Secondary
    addGroup(16, 0.6, 1.0, 0.08, 0.18, false, 2); // Dust

    return particles;
  }

  List<_CosmicParticle> _generateQuantumField(Size size) {
    final rand = Random(42);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final minDim = min(size.width, size.height);
    final particles = <_CosmicParticle>[];

    void addBelt(
      int count,
      double minSize,
      double maxSize,
      double minAlpha,
      double maxAlpha,
      bool isHero,
      int group,
      double radiusBase,
    ) {
      for (int i = 0; i < count; i++) {
        final phase = rand.nextDouble() * pi * 2;
        final r = radiusBase + (rand.nextDouble() - 0.5) * minDim * 0.05;

        particles.add(
          _CosmicParticle(
            xRaw: cx + cos(phase) * r,
            yRaw: cy + sin(phase) * r * 0.35,
            zRaw: rand.nextDouble() * 2.0 - 1.0,
            baseSize: minSize + rand.nextDouble() * (maxSize - minSize),
            opacity: minAlpha + rand.nextDouble() * (maxAlpha - minAlpha),
            color: _pickWeightedColor(
              rand,
              widget.primaryColor,
              widget.secondaryColor,
              tertiaryColor: context.colors.particleColor,
              primaryWeight: 0.5,
              secondaryWeight: 0.3,
            ),
            isHero: isHero,
            group: group,
            orbitPhase:
                phase, // Store the phase to update positions if needed, or just let it rotate via matrix
            twinkleCycles: rand.nextInt(6) + 3,
          ),
        );
      }
    }

    // Non-belt halo
    for (int i = 0; i < 8; i++) {
      particles.add(
        _CosmicParticle(
          xRaw: cx + (rand.nextDouble() * size.width - cx) * 0.8,
          yRaw: cy + (rand.nextDouble() * size.height - cy) * 0.8,
          zRaw: rand.nextDouble() * 2.0 - 1.0,
          baseSize: 1.2 + rand.nextDouble() * 0.6,
          opacity: 0.25 + rand.nextDouble() * 0.20,
          color: widget.secondaryColor,
          isHero: false,
          group: 2,
          orbitPhase: rand.nextDouble() * pi * 2,
          twinkleCycles: rand.nextInt(4) + 2,
        ),
      );
    }

    addBelt(22, 0.7, 1.2, 0.12, 0.26, false, 0, minDim * 0.22); // Belt 0 dust
    addBelt(12, 1.6, 2.2, 0.40, 0.70, true, 1, minDim * 0.31); // Belt 1 bright
    addBelt(
      16,
      0.9,
      1.5,
      0.18,
      0.38,
      false,
      1,
      minDim * 0.31,
    ); // Belt 1 secondary

    return particles;
  }

  List<_CosmicParticle> _generateAuroraBorealis(Size size) {
    final rand = Random(42);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final particles = <_CosmicParticle>[];

    Color ribbonColor(int group) {
      if (group == 0) return widget.primaryColor;
      if (group == 1) return widget.secondaryColor;
      return Color.lerp(widget.primaryColor, widget.secondaryColor, 0.5)!;
    }

    // Ribbon nodes (36)
    for (int i = 0; i < 36; i++) {
      int group = i % 3;
      particles.add(
        _CosmicParticle(
          xRaw: cx + (rand.nextDouble() * size.width * 1.5 - cx * 1.5),
          yRaw: cy, // yRaw will be computed in paint based on x
          zRaw: rand.nextDouble() * 2.0 - 1.0,
          baseSize: 10 + rand.nextDouble() * 8,
          opacity: 0.035 + rand.nextDouble() * 0.055,
          color: ribbonColor(group),
          isHero: false,
          group: group, // ribbon index
          orbitPhase: rand.nextDouble() * pi * 2, // phase offset
          twinkleCycles: rand.nextInt(3) + 1,
        ),
      );
    }

    // Accent sparks (18)
    for (int i = 0; i < 18; i++) {
      int group = i % 3;
      particles.add(
        _CosmicParticle(
          xRaw: cx + (rand.nextDouble() * size.width * 1.5 - cx * 1.5),
          yRaw: cy,
          zRaw: rand.nextDouble() * 2.0 - 1.0,
          baseSize: 1.2 + rand.nextDouble() * 0.8,
          opacity: 0.22 + rand.nextDouble() * 0.18,
          color: rand.nextBool() ? context.colors.particleColor : widget.primaryColor,
          isHero: true, // sparks
          group: group + 3,
          orbitPhase: rand.nextDouble() * pi * 2,
          twinkleCycles: rand.nextInt(5) + 3,
        ),
      );
    }

    // Star dust (30)
    for (int i = 0; i < 30; i++) {
      particles.add(
        _CosmicParticle(
          xRaw: cx + (rand.nextDouble() * size.width - cx) * 1.5,
          yRaw: cy + (rand.nextDouble() * size.height - cy) * 1.5,
          zRaw: rand.nextDouble() * 2.0 - 1.0,
          baseSize: 0.6 + rand.nextDouble() * 0.5,
          opacity: 0.08 + rand.nextDouble() * 0.12,
          color: context.colors.particleColor,
          isHero: false,
          group: 6,
          orbitPhase: rand.nextDouble() * pi * 2,
          twinkleCycles: rand.nextInt(4) + 2,
        ),
      );
    }

    return particles;
  }

  Color _pickWeightedColor(
    Random rand,
    Color primary,
    Color secondary, {
    required Color tertiaryColor,
    required double primaryWeight,
    required double secondaryWeight,
  }) {
    final roll = rand.nextDouble();
    if (roll < primaryWeight) return primary;
    if (roll < primaryWeight + secondaryWeight) return secondary;
    return tertiaryColor;
  }
}

class _CosmicParticle {
  final double xRaw;
  final double yRaw;
  final double zRaw;
  final double baseSize;
  final double opacity;
  final Color color;
  final bool isHero;
  final int group;
  final double orbitPhase;
  final int twinkleCycles;

  _CosmicParticle({
    required this.xRaw,
    required this.yRaw,
    required this.zRaw,
    required this.baseSize,
    required this.opacity,
    required this.color,
    required this.isHero,
    required this.group,
    required this.orbitPhase,
    required this.twinkleCycles,
  });
}

class _ProjectedParticle {
  final _CosmicParticle p;
  final double px;
  final double py;
  final double pz;

  _ProjectedParticle(this.p, this.px, this.py, this.pz);
}

class _ToolCosmicPainter extends CustomPainter {
  final Animation<double> mainController;
  final Animation<double> entranceController;
  final Animation<double> entranceCurve;
  final Animation<double> thinkingController;
  final Animation<double> chatController;

  final List<_CosmicParticle> particles;
  final String cosmicIdentity;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final Color vignetteColor;
  final Color particleColor;

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _blurPaint = Paint()
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
  final Paint _ringBlurPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 14
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

  Size? _lastSize;
  Paint? _vignettePaint;

  _ToolCosmicPainter({
    required this.mainController,
    required this.entranceController,
    required this.entranceCurve,
    required this.thinkingController,
    required this.chatController,
    required this.particles,
    required this.cosmicIdentity,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.vignetteColor,
    required this.particleColor,
  }) : super(
         repaint: Listenable.merge([
           mainController,
           entranceController,
           thinkingController,
           chatController,
         ]),
       );

  void _rebuildVignette(Size size) {
    _lastSize = size;
    _vignettePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.transparent,
          vignetteColor.withValues(alpha: 0.2),
          vignetteColor.withValues(alpha: 0.6),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(backgroundColor, BlendMode.srcOver);

    final openValue = entranceCurve.value;
    if (openValue <= 0) return;

    if (_lastSize != size) {
      _rebuildVignette(size);
    }

    final chatValue = chatController.value;
    final globalScale = 1.0 - (chatValue * 0.25);
    final globalOpacity = 1.0 - (chatValue * 0.65);

    canvas.save();

    // Zoom in on entrance
    final entranceScale = 1.18 - (0.18 * openValue);
    final scale = globalScale * entranceScale;

    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale, scale);
    canvas.translate(-size.width / 2, -size.height / 2);

    switch (cosmicIdentity) {
      case 'solar_corona':
        _paintSolarCorona(canvas, size, openValue, globalOpacity);
        break;
      case 'lunar_nebula':
        _paintLunarNebula(canvas, size, openValue, globalOpacity);
        break;
      case 'marble_cosmos':
        _paintMarbleCosmos(canvas, size, openValue, globalOpacity);
        break;
      case 'quantum_field':
        _paintQuantumField(canvas, size, openValue, globalOpacity);
        break;
      case 'aurora_borealis':
        _paintAuroraBorealis(canvas, size, openValue, globalOpacity);
        break;
      default:
        _paintLunarNebula(canvas, size, openValue, globalOpacity);
        break;
    }

    canvas.restore();

    final vignetteOpacity = openValue * globalOpacity;
    _vignettePaint!.colorFilter = ColorFilter.mode(
      particleColor.withValues(alpha: vignetteOpacity),
      BlendMode.modulate,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      _vignettePaint!,
    );
  }

  List<_ProjectedParticle> _projectParticles(Size size, Matrix4 matrix) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final projected = <_ProjectedParticle>[];

    for (final p in particles) {
      final double x = p.xRaw - cx;
      final double y = p.yRaw - cy;
      final double z = p.zRaw;

      final m = matrix.storage;
      final double w = m[3] * x + m[7] * y + m[11] * z + m[15];
      final double vx = (m[0] * x + m[4] * y + m[8] * z + m[12]) / w;
      final double vy = (m[1] * x + m[5] * y + m[9] * z + m[13]) / w;
      final double vz = (m[2] * x + m[6] * y + m[10] * z + m[14]) / w;

      final factor = 1.0 / (1.0 + vz * 0.001);
      final px = cx + vx * factor;
      final py = cy + vy * factor;
      projected.add(_ProjectedParticle(p, px, py, vz));
    }

    return projected;
  }

  void _drawCore(Canvas canvas, Size size, double coreRadius, double alpha) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final background = vignetteColor;
    final corePaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              background.withValues(alpha: alpha),
              background.withValues(alpha: 0.8 * alpha),
              Colors.transparent,
            ],
            stops: const [0.0, 0.7, 1.0],
          ).createShader(
            Rect.fromCircle(center: Offset(cx, cy), radius: coreRadius * 1.5),
          );

    canvas.drawCircle(Offset(cx, cy), coreRadius * 1.5, corePaint);
  }

  void _drawReflection(
    Canvas canvas,
    Size size,
    double coreRadius,
    double alpha,
  ) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: coreRadius);

    final refPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          particleColor.withValues(alpha: 0.08 * alpha),
          Colors.transparent,
        ],
        stops: const [0.0, 0.4],
      ).createShader(rect);

    canvas.drawCircle(Offset(cx, cy), coreRadius, refPaint);
  }

  double _getEntranceAlpha(double openValue) {
    return max(0.0, (openValue - 0.18) / 0.82);
  }

  void _paintSolarCorona(
    Canvas canvas,
    Size size,
    double openValue,
    double globalOpacity,
  ) {
    final t = mainController.value;
    final thinkValue = thinkingController.value;
    final speed = 1.0 + (thinkValue * 0.3); // up to 1.3x
    final tVal = t * speed;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final minDim = min(size.width, size.height);
    final coreRadius = 0.17 * minDim;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(1.22)
      ..rotateY(sin(tVal * pi * 2) * 0.08)
      ..rotateZ(-tVal * pi * 2);

    final projected = _projectParticles(size, matrix);
    final backParticles = projected.where((p) => p.pz > 0).toList();
    final frontParticles = projected.where((p) => p.pz <= 0).toList();

    final coreAlpha = openValue / 0.55 >= 1.0 ? 1.0 : openValue / 0.55;
    final particleEntAlpha = _getEntranceAlpha(openValue);

    _drawParticleList(
      canvas,
      backParticles,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
    );
    _drawCore(canvas, size, coreRadius, coreAlpha * globalOpacity);

    // Plasma blobs
    final blobOffset = coreRadius * 0.4;
    final warmColor = primaryColor;
    final coolColor = secondaryColor;

    void paintBlob(Color c, Offset center, double r, double baseAlpha) {
      _blurPaint.color = c.withValues(alpha: baseAlpha * 0.60);
      _blurPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
      canvas.drawCircle(center, r * 1.5, _blurPaint);
      _blurPaint.maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        20,
      ); // restore default
    }

    paintBlob(
      warmColor,
      Offset(
        cx + cos(tVal * pi * 2) * blobOffset,
        cy + sin(tVal * pi * 2) * blobOffset,
      ),
      coreRadius * 0.8,
      0.4 * coreAlpha * globalOpacity,
    );

    paintBlob(
      coolColor,
      Offset(
        cx + cos(-tVal * pi * 2) * blobOffset,
        cy + sin(-tVal * pi * 2) * blobOffset,
      ),
      coreRadius * 0.8,
      0.4 * coreAlpha * globalOpacity,
    );

    // Glow rings
    final rings = [0.32, 0.42, 0.52];
    final ringAlphas = [0.10, 0.06, 0.03];
    for (int i = 0; i < rings.length; i++) {
      final ringShader =
          LinearGradient(
            colors: [
              primaryColor.withValues(
                alpha: ringAlphas[i] * coreAlpha * globalOpacity,
              ),
              secondaryColor.withValues(
                alpha: ringAlphas[i] * coreAlpha * globalOpacity,
              ),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(cx, cy), radius: minDim * rings[i]),
          );

      _ringBlurPaint.shader = ringShader;
      _ringBlurPaint.strokeWidth = 2.5;
      _ringBlurPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(Offset(cx, cy), minDim * rings[i], _ringBlurPaint);
    }

    _drawParticleList(
      canvas,
      frontParticles,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
    );
    _drawReflection(canvas, size, coreRadius, coreAlpha * globalOpacity);
  }

  void _paintLunarNebula(
    Canvas canvas,
    Size size,
    double openValue,
    double globalOpacity,
  ) {
    final t = mainController.value;
    final thinkValue = thinkingController.value;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final minDim = min(size.width, size.height);
    final coreRadius = 0.14 * minDim;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(0.85)
      ..rotateY(sin(t * pi * 2) * 0.06)
      ..rotateZ(-t * pi * 2 * 0.72);

    final projected = _projectParticles(size, matrix);
    final backParticles = projected.where((p) => p.pz > 0).toList();
    final frontParticles = projected.where((p) => p.pz <= 0).toList();

    final coreAlpha = openValue / 0.55 >= 1.0 ? 1.0 : openValue / 0.55;
    final particleEntAlpha = _getEntranceAlpha(openValue);

    _drawParticleList(
      canvas,
      backParticles,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
    );

    // Core + crescent
    _drawCore(canvas, size, coreRadius, coreAlpha * globalOpacity);

    final moonAlpha = 0.8 * coreAlpha * globalOpacity;

    // Subtle moon glow
    _blurPaint.color = particleColor.withValues(
      alpha: 0.15 * coreAlpha * globalOpacity,
    );
    _blurPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(cx, cy), coreRadius * 1.1, _blurPaint);

    _fillPaint.color = particleColor.withValues(alpha: moonAlpha);
    canvas.drawCircle(Offset(cx, cy), coreRadius * 0.9, _fillPaint);

    _fillPaint.color = vignetteColor.withValues(alpha: moonAlpha);
    canvas.drawCircle(
      Offset(cx + coreRadius * 0.28, cy - coreRadius * 0.10),
      coreRadius * 0.9,
      _fillPaint,
    );

    // Nebula blobs
    final nebAlpha = (1.0 + thinkValue * 0.12) * coreAlpha * globalOpacity;
    final radii = [56.0, 72.0, 88.0];
    final alphas = [0.25, 0.20, 0.15];
    final speeds = [1.0, 1.3, 0.8];

    _blurPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    for (int i = 0; i < 3; i++) {
      final dx = cos(t * pi * 2 * speeds[i] + i) * 30;
      final dy = sin(t * pi * 2 * speeds[i] * 0.7 + i) * 30;
      final blobColor = (i % 2 == 0 ? primaryColor : secondaryColor);
      final baseAlpha = alphas[i] * nebAlpha;
      final r = radii[i];

      _blurPaint.color = blobColor.withValues(alpha: baseAlpha);
      canvas.drawCircle(Offset(cx + dx, cy + dy), r * 1.2, _blurPaint);
    }

    _drawParticleList(
      canvas,
      frontParticles,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
    );
    _drawReflection(canvas, size, coreRadius, coreAlpha * globalOpacity);
  }

  void _paintMarbleCosmos(
    Canvas canvas,
    Size size,
    double openValue,
    double globalOpacity,
  ) {
    final t = mainController.value;
    final thinkValue = thinkingController.value;

    final minDim = min(size.width, size.height);
    final coreRadius = 0.12 * minDim;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(0.60)
      ..rotateY(sin(t * pi * 2) * 0.03)
      ..rotateZ(-t * pi * 2 * 0.18);

    final projected = _projectParticles(size, matrix);
    final backParticles = projected.where((p) => p.pz > 0).toList();
    final frontParticles = projected.where((p) => p.pz <= 0).toList();

    final coreAlpha = openValue / 0.55 >= 1.0 ? 1.0 : openValue / 0.55;
    final particleEntAlpha = _getEntranceAlpha(openValue);

    _drawParticleList(
      canvas,
      backParticles,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
    );
    _drawCore(canvas, size, coreRadius, coreAlpha * globalOpacity);

    // Anchor glows behind hero nodes
    for (final p in frontParticles) {
      if (p.p.isHero) {
        final glowAlpha =
            (0.18 + thinkValue * 0.08) * particleEntAlpha * globalOpacity;
        _fillPaint.color = primaryColor.withValues(alpha: glowAlpha);
        _fillPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(Offset(p.px, p.py), 7.5, _fillPaint);
        _fillPaint.maskFilter = null;
      }
    }

    // Dot bridges between heroes
    final heroes = frontParticles.where((p) => p.p.isHero).toList();
    for (int i = 0; i < heroes.length; i++) {
      for (int j = i + 1; j < heroes.length; j++) {
        final p1 = heroes[i];
        final p2 = heroes[j];
        final dx = p1.px - p2.px;
        final dy = p1.py - p2.py;
        final dist = sqrt(dx * dx + dy * dy);

        if (dist < 150) {
          final count = 10;
          for (int k = 1; k < count; k++) {
            final f = k / count;
            final px = p1.px - dx * f;
            final py = p1.py - dy * f;
            _fillPaint.color = secondaryColor.withValues(
              alpha: 0.16 * particleEntAlpha * globalOpacity,
            );
            canvas.drawCircle(Offset(px, py), 0.5, _fillPaint);
          }
        }
      }
    }

    _drawParticleList(
      canvas,
      frontParticles,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
    );
    _drawReflection(canvas, size, coreRadius, coreAlpha * globalOpacity);
  }

  void _paintQuantumField(
    Canvas canvas,
    Size size,
    double openValue,
    double globalOpacity,
  ) {
    final t = mainController.value;
    final thinkValue = thinkingController.value;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final minDim = min(size.width, size.height);
    final coreRadius = 0.15 * minDim;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(1.18)
      ..rotateY(sin(t * pi * 2) * 0.06)
      ..rotateZ(-t * pi * 2 * 0.65);

    final projected = _projectParticles(size, matrix);
    final backParticles = projected.where((p) => p.pz > 0).toList();
    final frontParticles = projected.where((p) => p.pz <= 0).toList();

    final coreAlpha = openValue / 0.55 >= 1.0 ? 1.0 : openValue / 0.55;
    final particleEntAlpha = _getEntranceAlpha(openValue);

    final beltExp =
        1.0 +
        (thinkValue *
            0.05); // lerpDouble(0.0, 0.05, thinkValue) -> scale multiplier
    if (thinkValue > 0) {
      // Modify positions slightly for belt expansion
      for (final p in backParticles) {
        if (p.p.group <= 1) {
          // Belts
          // Just let matrix do the work, belt expansion is tricky to apply perfectly without changing xRaw/yRaw
          // We can scale from center
        }
      }
    }

    // Instead of changing xRaw, we apply a local scale for the belt before projecting?
    // The requirement says "slight belt expansion lerpDouble(0.0, 0.05, thinkingValue)"
    // We can do this by scaling xRaw/yRaw relative to center
    List<_ProjectedParticle> applyBeltExpansion(List<_ProjectedParticle> list) {
      if (thinkValue == 0) return list;
      final out = <_ProjectedParticle>[];
      for (final p in list) {
        if (p.p.group <= 1) {
          final expX = cx + (p.px - cx) * beltExp;
          final expY = cy + (p.py - cy) * beltExp;
          out.add(_ProjectedParticle(p.p, expX, expY, p.pz));
        } else {
          out.add(p);
        }
      }
      return out;
    }

    final expBack = applyBeltExpansion(backParticles);
    final expFront = applyBeltExpansion(frontParticles);

    _drawParticleList(
      canvas,
      expBack,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
      isQuantum: true,
    );
    _drawCore(canvas, size, coreRadius, coreAlpha * globalOpacity);

    // Outer glow ring
    final glowMult = 1.0 + (thinkValue * 0.35); // +35% glow
    final outerShader =
        LinearGradient(
          colors: [
            primaryColor.withValues(
              alpha: 0.15 * glowMult * coreAlpha * globalOpacity,
            ),
            secondaryColor.withValues(
              alpha: 0.15 * glowMult * coreAlpha * globalOpacity,
            ),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: coreRadius * 1.5),
        );

    _ringBlurPaint.shader = outerShader;
    _ringBlurPaint.strokeWidth = 3.0;
    _ringBlurPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(cx, cy), coreRadius * 1.5, _ringBlurPaint);

    _drawParticleList(
      canvas,
      expFront,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
      isQuantum: true,
    );
    _drawReflection(canvas, size, coreRadius, coreAlpha * globalOpacity);
  }

  void _paintAuroraBorealis(
    Canvas canvas,
    Size size,
    double openValue,
    double globalOpacity,
  ) {
    final t = mainController.value;
    final thinkValue = thinkingController.value;

    final cy = size.height / 2;
    final minDim = min(size.width, size.height);
    final coreRadius = 0.10 * minDim;

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(0.20);

    final projected = _projectParticles(size, matrix);
    final backParticles = projected.where((p) => p.pz > 0).toList();
    final frontParticles = projected.where((p) => p.pz <= 0).toList();

    final coreAlpha = openValue / 0.55 >= 1.0 ? 1.0 : openValue / 0.55;
    final particleEntAlpha = _getEntranceAlpha(openValue);

    List<_ProjectedParticle> getAuroraProjected(List<_ProjectedParticle> list) {
      return list.map((p) {
        if (p.p.group <= 5) {
          // Ribbons & accents
          final ribbonIdx = p.p.group % 3;
          final speed = 1.0 + ribbonIdx * 0.5;
          final amp = 40.0 + ribbonIdx * 15.0;
          final xNorm = p.px / size.width;
          final yOffset =
              sin((xNorm * 2 + p.p.orbitPhase + t * speed) * pi * 2) * amp;
          return _ProjectedParticle(p.p, p.px, cy + yOffset, p.pz);
        }
        return p;
      }).toList();
    }

    final aurBack = getAuroraProjected(backParticles);
    final aurFront = getAuroraProjected(frontParticles);

    _drawParticleList(
      canvas,
      aurBack,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
      isAurora: true,
    );
    _drawCore(canvas, size, coreRadius, coreAlpha * globalOpacity);
    _drawParticleList(
      canvas,
      aurFront,
      particleEntAlpha * globalOpacity,
      t,
      thinkValue,
      isAurora: true,
    );
    _drawReflection(canvas, size, coreRadius, coreAlpha * globalOpacity);
  }

  void _drawParticleList(
    Canvas canvas,
    List<_ProjectedParticle> list,
    double alphaMult,
    double t,
    double thinkValue, {
    bool isQuantum = false,
    bool isAurora = false,
  }) {
    for (final proj in list) {
      final p = proj.p;
      final px = proj.px;
      final py = proj.py;
      final pz = proj.pz;

      // Depth scaling
      final depthScale = 1.0 / (1.0 + pz * 0.001);
      final size = p.baseSize * depthScale;

      double opacity = p.opacity;

      // Twinkle
      final twinkle =
          (sin(t * pi * 2 * p.twinkleCycles + p.orbitPhase * pi * 2) + 1.0) /
          2.0;
      opacity = opacity * (0.6 + twinkle * 0.4);

      // Hero alpha boost
      if (cosmicIdentity == 'solar_corona' && p.isHero) {
        opacity += 0.18 * thinkValue;
      }

      // Aurora accents alpha boost
      if (isAurora && p.group >= 3 && p.group <= 5) {
        opacity += 0.3 * thinkValue;
      }

      // Aurora ribbon glow boost
      if (isAurora && p.group <= 2) {
        opacity += 0.15 * thinkValue;
      }

      final finalAlpha = (opacity * alphaMult).clamp(0.0, 1.0);

      _fillPaint.color = p.color.withValues(alpha: finalAlpha);

      if (isAurora && p.group <= 2) {
        _fillPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(px, py),
            width: size * 4.0,
            height: size * 1.5,
          ),
          _fillPaint,
        );
        _fillPaint.maskFilter = null;
      } else {
        if (p.isHero) {
          final sigma = (isAurora && p.group >= 3 && p.group <= 5) ? 3.0 : 4.0;
          _fillPaint.maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);
          canvas.drawCircle(Offset(px, py), size * 2.5, _fillPaint);
          _fillPaint.maskFilter = null;
        }
        canvas.drawCircle(Offset(px, py), size, _fillPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ToolCosmicPainter oldDelegate) {
    return oldDelegate.particles != particles ||
        oldDelegate.cosmicIdentity != cosmicIdentity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.vignetteColor != vignetteColor ||
        oldDelegate.particleColor != particleColor;
  }
}
