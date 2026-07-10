import 'dart:ui';

import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/utils/haptic_helper.dart';
import 'package:aether/widgets/aether_sparkle_icon.dart';

class EtherealNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const EtherealNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(32);

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 24, left: 32, right: 32),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: context.colors.bentoBackground.withValues(alpha: 0.42),
                borderRadius: borderRadius,
                border: Border.all(color: context.colors.bentoBorder, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildNavItem(PhosphorIconsRegular.squaresFour, 0),
                    _buildCustomNavItem(
                      (color) => AetherSparkleIcon(color: color, size: 24),
                      1,
                    ),
                    _buildNavItem(
                      PhosphorIconsRegular.clockCounterClockwise,
                      2,
                    ),
                    _buildNavItem(PhosphorIconsRegular.userCircle, 3),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    return _NavItem(
      iconBuilder: (color) => Icon(icon, color: color, size: 24),
      isActive: currentIndex == index,
      onTap: () {
        HapticHelper.lightImpact();
        onTabSelected(index);
      },
    );
  }

  Widget _buildCustomNavItem(Widget Function(Color) iconBuilder, int index) {
    return _NavItem(
      iconBuilder: iconBuilder,
      isActive: currentIndex == index,
      onTap: () {
        HapticHelper.lightImpact();
        onTabSelected(index);
      },
    );
  }
}

class _NavItem extends StatefulWidget {
  final Widget Function(Color) iconBuilder;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.iconBuilder,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: widget.isActive
                ? [
                    BoxShadow(
                      color: context.colors.accentPrimary.withValues(
                        alpha: 0.4,
                      ),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: widget.iconBuilder(
            widget.isActive
                ? context.colors.accentPrimary
                : context.colors.textSecondary.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
