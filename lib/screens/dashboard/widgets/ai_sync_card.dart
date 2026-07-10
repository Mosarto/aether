import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/widgets/bento_card.dart';
import 'package:aether/widgets/aether_sparkle_icon.dart';
import 'package:flutter/material.dart';

class AISyncCard extends StatefulWidget {
  final String? syncMessage;

  const AISyncCard({super.key, this.syncMessage});

  @override
  State<AISyncCard> createState() => _AISyncCardState();
}

class _AISyncCardState extends State<AISyncCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: AISyncPainter(_controller, context.colors),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AetherSparkleIcon(
                      color: context.colors.accentSecondary,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Sintonia',
                      style: context.typography.h2.copyWith(fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Text(
                    widget.syncMessage?.isNotEmpty == true
                        ? widget.syncMessage!
                        : 'Sua mensagem cósmica chegará ao amanhecer...',
                    style: context.typography.body.copyWith(
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                      fontSize: 13,
                      color: context.colors.textPrimary.withValues(alpha: 0.9),
                    ),
                    overflow: TextOverflow.fade,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AISyncPainter extends CustomPainter {
  final Animation<double> animation;
  final AppThemeColors colors;

  final Paint _ringPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  AISyncPainter(this.animation, this.colors) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final animationValue = animation.value;
    final center = Offset(size.width * 0.85, size.height * 0.85);

    for (int i = 0; i < 3; i++) {
      final progress = (animationValue + (i * 0.33)) % 1.0;
      final radius = size.width * progress;
      final opacity = (1.0 - progress) * 0.25;

      _ringPaint.color = colors.accentSecondary.withValues(alpha: opacity);

      canvas.drawCircle(center, radius, _ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AISyncPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}
