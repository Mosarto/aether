import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:aether/utils/haptic_helper.dart';

class ChatStartupChips extends StatelessWidget {
  final ValueChanged<String> onSelectTopic;

  const ChatStartupChips({super.key, required this.onSelectTopic});

  static final _suggestions = [
    _ChipData(icon: PhosphorIconsRegular.sparkle, label: "Ansiedade"),
    _ChipData(icon: PhosphorIconsRegular.brain, label: "Disciplina"),
    _ChipData(icon: PhosphorIconsRegular.heart, label: "Gratidão"),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: _suggestions.asMap().entries.map((entry) {
        final index = entry.key;
        final chip = entry.value;

        return _GlassChip(
              icon: chip.icon,
              label: chip.label,
              onTap: () => onSelectTopic(chip.label),
            )
            .animate()
            .fadeIn(
              duration: 600.ms,
              delay: (100 * index).ms,
              curve: Curves.easeOutQuad,
            )
            .slideY(
              begin: 0.15,
              end: 0,
              duration: 600.ms,
              delay: (100 * index).ms,
              curve: Curves.easeOutQuad,
            );
      }).toList(),
    );
  }
}

class _ChipData {
  final IconData? icon;
  final String label;

  const _ChipData({this.icon, required this.label});
}

class _GlassChip extends StatefulWidget {
  final IconData? icon;
  final String label;
  final VoidCallback onTap;

  const _GlassChip({this.icon, required this.label, required this.onTap});

  @override
  State<_GlassChip> createState() => _GlassChipState();
}

class _GlassChipState extends State<_GlassChip> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        HapticHelper.lightImpact();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.bentoBackground.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: context.colors.surfaceOverlay.withValues(alpha: 0.65),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.icon!,
                    color: context.colors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      color: context.colors.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
