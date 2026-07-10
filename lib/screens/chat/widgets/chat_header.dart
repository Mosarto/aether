import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'dart:math';
import 'package:aether/utils/haptic_helper.dart';

class ChatHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isThinking;
  final VoidCallback onBack;
  final VoidCallback? onViewHistory;

  const ChatHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.isThinking = false,
    required this.onBack,
    this.onViewHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.colors.background.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: context.colors.surfaceOverlay,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _HeaderActionButton(
              icon: PhosphorIconsBold.caretLeft,
              onPressed: onBack,
              isSecondary: true,
            ),
            const SizedBox(width: 12),
            _SentinelOrb(isThinking: isThinking),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    color: context.colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontFamily: 'Space Grotesk',
                      color: context.colors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ],
            ),
            const Spacer(),
            if (onViewHistory != null)
              _HeaderActionButton(
                icon: PhosphorIconsRegular.clockCounterClockwise,
                onPressed: onViewHistory!,
                isSecondary: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _SentinelOrb extends StatefulWidget {
  final bool isThinking;

  const _SentinelOrb({required this.isThinking});

  @override
  State<_SentinelOrb> createState() => _SentinelOrbState();
}

class _SentinelOrbState extends State<_SentinelOrb>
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
    return SizedBox(
      width: 28,
      height: 28,
      child: CustomPaint(
        painter: _SentinelOrbPainter(
          animation: _controller,
          isThinking: widget.isThinking,
          colors: context.colors,
        ),
      ),
    );
  }
}

class _SentinelOrbPainter extends CustomPainter {
  final Animation<double> animation;
  final bool isThinking;
  final AppThemeColors colors;

  late final Color _coreColor = isThinking
      ? colors.accentPrimary
      : colors.accentSecondary;
  late final Color _glowColor = _coreColor.withValues(
    alpha: isThinking ? 0.6 : 0.4,
  );
  late final Color _ringColor = _coreColor.withValues(alpha: 0.8);

  final Paint _glowPaint = Paint();
  late final Paint _voidPaint = Paint()..color = colors.background;
  final Paint _ringPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  late final Paint _particlePaint = Paint()
    ..color = colors.particleColor
    ..style = PaintingStyle.fill;

  _SentinelOrbPainter({
    required this.animation,
    required this.isThinking,
    required this.colors,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final animationValue = animation.value;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final pulse = sin(animationValue * pi * 2);
    final breathingRadius = radius * (0.8 + (pulse * 0.1));

    _glowPaint.color = _glowColor;
    canvas.drawCircle(center, breathingRadius, _glowPaint);

    canvas.drawCircle(center, breathingRadius * 0.6, _voidPaint);

    _ringPaint.color = _ringColor;
    canvas.drawCircle(center, breathingRadius * 0.6, _ringPaint);

    if (isThinking) {
      for (int i = 0; i < 3; i++) {
        final angle = (animationValue * pi * 10) + (i * pi * 2 / 3);
        final pCenter =
            center + Offset(cos(angle) * radius, sin(angle) * radius);
        canvas.drawCircle(pCenter, 1.5, _particlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SentinelOrbPainter oldDelegate) {
    return oldDelegate.isThinking != isThinking || oldDelegate.colors != colors;
  }
}

class _HeaderActionButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isSecondary;

  const _HeaderActionButton({
    required this.icon,
    required this.onPressed,
    this.isSecondary = false,
  });

  @override
  State<_HeaderActionButton> createState() => _HeaderActionButtonState();
}

class _HeaderActionButtonState extends State<_HeaderActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        HapticHelper.lightImpact();
        widget.onPressed();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Icon(
            widget.icon,
            size: widget.isSecondary ? 20 : 18,
            color: widget.isSecondary
                ? context.colors.textSecondary
                : context.colors.onSurface,
          ),
        ),
      ),
    );
  }
}
