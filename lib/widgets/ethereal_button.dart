import 'package:aether/utils/app_theme_extensions.dart';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:aether/utils/haptic_helper.dart';

enum EtherealButtonVariant { primary, secondary, outline, danger }

class EtherealButton extends StatefulWidget {
  final VoidCallback onTap;
  final String text;
  final bool isLoading;
  final double width;
  final EtherealButtonVariant variant;

  const EtherealButton({
    super.key,
    required this.onTap,
    required this.text,
    this.isLoading = false,
    this.width = double.infinity,
    this.variant = EtherealButtonVariant.primary,
  });

  @override
  State<EtherealButton> createState() => _EtherealButtonState();
}

class _EtherealButtonState extends State<EtherealButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isCtaPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 45),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = switch (widget.variant) {
      EtherealButtonVariant.primary => context.colors.textPrimary.withValues(
        alpha: 0.9,
      ),
      EtherealButtonVariant.secondary => context.colors.textPrimary.withValues(
        alpha: 0.8,
      ),
      EtherealButtonVariant.outline => context.colors.textSecondary,
      EtherealButtonVariant.danger => Colors.redAccent.withValues(alpha: 0.9),
    };

    final spinnerColor = widget.variant == EtherealButtonVariant.danger
        ? Colors.redAccent
        : context.colors.accentPrimary;

    return GestureDetector(
      onTapDown: (_) {
        if (widget.isLoading) return;
        setState(() => _isCtaPressed = true);
      },
      onTapCancel: () {
        setState(() => _isCtaPressed = false);
      },
      onTap: () {
        if (widget.isLoading) return;
        setState(() => _isCtaPressed = false);
        HapticHelper.lightImpact();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _isCtaPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: widget.width,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _EtherealButtonPainter(
                  _controller,
                  widget.variant,
                  context.colors,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    child: widget.isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: spinnerColor,
                            ),
                          )
                        : Text(
                            widget.text,
                            style: context.typography.h2.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: textColor,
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
    );
  }
}

class _EtherealButtonPainter extends CustomPainter {
  final AnimationController controller;
  final EtherealButtonVariant variant;
  final AppThemeColors colors;

  final Paint _goldGlow = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
  final Paint _cyanGlow = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
  final Paint _redGlow = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
  final Paint _fillPaint = Paint();
  final Paint _borderPaint = Paint()..style = PaintingStyle.stroke;

  Size? _cachedSize;
  Shader? _cachedFillShader;

  late final List<Color> _fillColors = _buildFillColors();

  _EtherealButtonPainter(this.controller, this.variant, this.colors)
    : super(repaint: controller);

  List<Color> _buildFillColors() {
    return switch (variant) {
      EtherealButtonVariant.primary => [
        colors.accentPrimary.withValues(alpha: 0.20),
        colors.bentoBackground.withValues(alpha: 0.55),
        colors.bentoBackground.withValues(alpha: 0.55),
        colors.accentSecondary.withValues(alpha: 0.20),
      ],
      EtherealButtonVariant.secondary => [
        colors.accentPrimary.withValues(alpha: 0.14),
        colors.accentSecondary.withValues(alpha: 0.10),
      ],
      EtherealButtonVariant.outline => [
        colors.bentoBackground.withValues(alpha: 0.1),
        colors.bentoBackground.withValues(alpha: 0.15),
        colors.bentoBackground.withValues(alpha: 0.15),
        colors.bentoBackground.withValues(alpha: 0.1),
      ],
      EtherealButtonVariant.danger => [
        Colors.redAccent.withValues(alpha: 0.15),
        colors.bentoBackground.withValues(alpha: 0.5),
        colors.bentoBackground.withValues(alpha: 0.5),
        Colors.redAccent.withValues(alpha: 0.10),
      ],
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final animationValue = controller.value;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24));
    final breath = sin(animationValue * pi * 4);
    final sweepAngle = animationValue * pi * 2;

    if (variant == EtherealButtonVariant.primary) {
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
    } else if (variant == EtherealButtonVariant.danger) {
      _redGlow.color = Colors.redAccent.withValues(alpha: 0.15 + breath * 0.05);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-10, rect.top - 4, size.width + 20, size.height + 8),
          const Radius.circular(36),
        ),
        _redGlow,
      );
    }

    if (_cachedSize != size) {
      _cachedSize = size;
      _cachedFillShader = LinearGradient(
        colors: _fillColors,
        stops: variant == EtherealButtonVariant.secondary
            ? const [0.0, 1.0]
            : const [0.0, 0.3, 0.7, 1.0],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(rect);
    }
    _fillPaint.shader = _cachedFillShader;
    canvas.drawRRect(rrect, _fillPaint);

    final double breathHigh = 0.5 + breath * 0.15;
    final double breathOutline = 0.15 + breath * 0.05;
    final double breathDanger = 0.4 + breath * 0.15;

    final List<Color> borderColors = switch (variant) {
      EtherealButtonVariant.primary => [
        colors.accentPrimary.withValues(alpha: breathHigh),
        Colors.white.withValues(alpha: 0.06),
        colors.accentSecondary.withValues(alpha: breathHigh),
        Colors.white.withValues(alpha: 0.06),
        colors.accentPrimary.withValues(alpha: breathHigh),
      ],
      EtherealButtonVariant.secondary => [
        colors.accentPrimary.withValues(alpha: 0.22),
        colors.accentPrimary.withValues(alpha: 0.22),
      ],
      EtherealButtonVariant.outline => [
        Colors.white.withValues(alpha: breathOutline),
        Colors.white.withValues(alpha: 0.05),
        Colors.white.withValues(alpha: breathOutline),
        Colors.white.withValues(alpha: 0.05),
        Colors.white.withValues(alpha: breathOutline),
      ],
      EtherealButtonVariant.danger => [
        Colors.redAccent.withValues(alpha: breathDanger),
        Colors.redAccent.withValues(alpha: 0.1),
        Colors.redAccent.withValues(alpha: breathDanger),
        Colors.redAccent.withValues(alpha: 0.1),
        Colors.redAccent.withValues(alpha: breathDanger),
      ],
    };

    _borderPaint
      ..strokeWidth = switch (variant) {
        EtherealButtonVariant.primary => 1.5,
        EtherealButtonVariant.secondary => 1.0,
        EtherealButtonVariant.outline => 1.5,
        EtherealButtonVariant.danger => 1.0,
      }
      ..shader = variant == EtherealButtonVariant.secondary
          ? null
          : SweepGradient(
              center: Alignment.center,
              startAngle: sweepAngle,
              endAngle: sweepAngle + pi * 2,
              colors: borderColors,
            ).createShader(rect)
      ..color = variant == EtherealButtonVariant.secondary
          ? colors.accentPrimary.withValues(alpha: 0.20)
          : Colors.white;
    canvas.drawRRect(rrect, _borderPaint);
  }

  @override
  bool shouldRepaint(covariant _EtherealButtonPainter oldDelegate) {
    return oldDelegate.variant != variant;
  }
}
