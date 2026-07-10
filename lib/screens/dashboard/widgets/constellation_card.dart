import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:aether/widgets/bento_card.dart';

class ConstellationCard extends StatefulWidget {
  final List<double> weeklyClarity;

  const ConstellationCard({super.key, required this.weeklyClarity});

  @override
  State<ConstellationCard> createState() => _ConstellationCardState();
}

class _ConstellationCardState extends State<ConstellationCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sua Frequência',
            style: context.typography.h2.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: ConstellationPainter(
                  widget.weeklyClarity,
                  _controller,
                  context.colors,
                  context.typography,
                ),
                size: const Size(double.infinity, double.infinity),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ConstellationPainter extends CustomPainter {
  final List<double> points;
  final AnimationController controller;
  final AppThemeColors colors;
  final AppThemeTypography typography;
  final List<String> days = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  late final Paint _linePaint = Paint()
    ..color = colors.accentSecondary.withValues(alpha: 0.3)
    ..strokeWidth = 1.0
    ..style = PaintingStyle.stroke;

  final Paint _glowPaint = Paint()..style = PaintingStyle.fill;

  final Paint _starPaint = Paint();

  List<TextPainter>? _cachedLabels;

  ConstellationPainter(
    this.points,
    this.controller,
    this.colors,
    this.typography,
  ) : super(repaint: controller);

  void _initLabels() {
    if (_cachedLabels != null) return;
    _cachedLabels = days.map((day) {
      final tp = TextPainter(
        text: TextSpan(
          text: day,
          style: typography.caption.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary.withValues(alpha: 0.6),
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      return tp;
    }).toList();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    _initLabels();

    final animationValue = controller.value;

    final double bottomPadding = 20.0;
    final double graphHeight = size.height - bottomPadding;

    _glowPaint.color = colors.accentSecondary.withValues(
      alpha: 0.3 + (0.3 * animationValue),
    );

    final double stepX =
        size.width / (points.length > 1 ? points.length - 1 : 1);
    final List<Offset> offsets = [];

    for (int i = 0; i < points.length; i++) {
      final double x = i * stepX;
      final double y = graphHeight - (points[i] * (graphHeight * 0.85));
      offsets.add(Offset(x, y));
    }

    final Path path = Path();
    path.moveTo(offsets.first.dx, offsets.first.dy);
    for (int i = 1; i < offsets.length; i++) {
      path.lineTo(offsets[i].dx, offsets[i].dy);
    }
    canvas.drawPath(path, _linePaint);

    for (int i = 0; i < offsets.length; i++) {
      final intensity = points[i];
      final radius = 2.0 + (intensity * 2.5);

      _starPaint.color = colors.accentPrimary.withValues(
        alpha: 0.5 + (intensity * 0.5),
      );

      canvas.drawCircle(offsets[i], radius * 2, _glowPaint);
      canvas.drawCircle(offsets[i], radius, _starPaint);

      if (i < _cachedLabels!.length) {
        final textPainter = _cachedLabels![i];

        double labelX = offsets[i].dx - (textPainter.width / 2);
        if (i == 0) labelX = 0;
        if (i == points.length - 1) labelX = size.width - textPainter.width;

        textPainter.paint(
          canvas,
          Offset(labelX, size.height - textPainter.height),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant ConstellationPainter oldDelegate) {
    return false;
  }
}
