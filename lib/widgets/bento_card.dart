import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:aether/utils/haptic_helper.dart';

class BentoCard extends StatefulWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool hasAuroraEffect;
  final bool isInteractive;

  const BentoCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(20.0),
    this.onTap,
    this.hasAuroraEffect = false,
    this.isInteractive = false,
  });

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  // Controller só existe quando há aurora — zero overhead nos cards sem efeito
  AnimationController? _auroraController;

  @override
  void initState() {
    super.initState();
    if (widget.hasAuroraEffect) {
      _auroraController = AnimationController(
        vsync: this,
        // 12s: mais lento = menos repaints por segundo = menos trabalho na GPU
        duration: const Duration(seconds: 12),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _auroraController?.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.isInteractive) return;
    setState(() => _isPressed = true);
  }

  void _handleTapCancel() {
    if (!widget.isInteractive) return;
    setState(() => _isPressed = false);
  }

  void _handleTap() {
    if (!widget.isInteractive) return;
    setState(() => _isPressed = false);
    HapticHelper.lightImpact();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(24);

    Widget cardContent = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: context.colors.bentoBackground.withValues(alpha: 0.72),
        borderRadius: borderRadius,
        border: Border.all(color: context.colors.bentoBorder, width: 1),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          clipBehavior: Clip.antiAlias,
          children: [
            if (widget.hasAuroraEffect)
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: AuroraPainter(_auroraController!, context.colors),
                  ),
                ),
              ),
            Padding(padding: widget.padding, child: widget.child),
          ],
        ),
      ),
    );

    if (widget.isInteractive || widget.onTap != null) {
      cardContent = GestureDetector(
        onTapDown: _handleTapDown,
        onTapCancel: _handleTapCancel,
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}

/// Aurora sutil — dois blobs de gradiente radial que se cruzam lentamente.
/// Sem MaskFilter. Sem blur GPU. Apenas fills com alpha baixíssimo.
/// 12s/reverse = ~1.4 repaints/s — imperceptível para o rasterizer.
class AuroraPainter extends CustomPainter {
  final Animation<double> animation;
  final AppThemeColors colors;

  final Paint _p = Paint()..style = PaintingStyle.fill;

  AuroraPainter(this.animation, this.colors) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value; // 0.0 → 1.0 → 0.0 (reverse)
    final w = size.width;
    final h = size.height;

    // Blob 1 — accentPrimary, desliza da esquerda para direita
    final c1 = Offset(w * (0.2 + t * 0.6), h * (0.3 + t * 0.2));
    _p.color = colors.accentPrimary.withValues(alpha: 0.10 * (1 - t * 0.4));
    canvas.drawCircle(c1, w * 0.65, _p);
    _p.color = colors.accentPrimary.withValues(alpha: 0.06 * (1 - t * 0.4));
    canvas.drawCircle(c1, w * 1.0, _p);

    // Blob 2 — accentSecondary, desliza em sentido inverso
    final c2 = Offset(w * (0.8 - t * 0.6), h * (0.7 - t * 0.2));
    _p.color = colors.accentSecondary.withValues(alpha: 0.10 * (0.4 + t * 0.6));
    canvas.drawCircle(c2, w * 0.65, _p);
    _p.color = colors.accentSecondary.withValues(alpha: 0.06 * (0.4 + t * 0.6));
    canvas.drawCircle(c2, w * 1.0, _p);
  }

  @override
  bool shouldRepaint(covariant AuroraPainter old) => old.colors != colors;
}
