import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/utils/haptic_helper.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:aether/data/providers/freemium_service.dart';

class EtherealChatInput extends StatefulWidget {
  final ValueChanged<String> onSend;
  final bool hasMessages;
  final String? hintText;

  const EtherealChatInput({
    super.key,
    required this.onSend,
    this.hasMessages = false,
    this.hintText,
  });

  @override
  State<EtherealChatInput> createState() => _EtherealChatInputState();
}

class _EtherealChatInputState extends State<EtherealChatInput> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    FreemiumService().init();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final freemium = FreemiumService();
    if (freemium.isInitialized && !freemium.canSendMessage) {
      // Depleted — trigger paywall via empty string signal
      widget.onSend('');
      return;
    }

    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: FreemiumService(),
      builder: (context, _) {
        final freemium = FreemiumService();
        final isDepleted = freemium.isInitialized && !freemium.canSendMessage;
        final remaining = freemium.remainingMessages;
        final total = FreemiumService.maxFreeMessages;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (freemium.isInitialized && widget.hasMessages) ...[
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Padding(
                  key: ValueKey(remaining),
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    isDepleted
                        ? 'SUA ENERGIA CÓSMICA SE ESGOTOU'
                        : 'ENERGIA ATUAL: $remaining/$total INTERAÇÕES',
                    style: context.typography.body.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: isDepleted
                          ? context.colors.warningPrimary.withValues(alpha: 0.8)
                          : context.colors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
            ],
            Container(
              margin: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
              decoration: BoxDecoration(
                color: context.colors.background.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDepleted
                      ? context.colors.warningPrimary.withValues(alpha: 0.3)
                      : context.colors.surfaceOverlay,
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: isDepleted
                              ? context.colors.warningPrimary.withValues(alpha: 0.04)
                              : context.colors.surfaceOverlay,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  (isDepleted
                                          ? context.colors.warningPrimary
                                          : context.colors.accentPrimary)
                                      .withValues(alpha: 0.05),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _controller,
                          readOnly: isDepleted,
                          onTap: isDepleted
                              ? () {
                                  widget.onSend('');
                                }
                              : null,
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            color: context.colors.onSurface,
                            fontSize: 15,
                          ),
                          minLines: 1,
                          maxLines: 5,
                          keyboardType: TextInputType.multiline,
                          decoration: InputDecoration(
                            hintText: isDepleted
                                ? "Desbloqueie o acesso ilimitado..."
                                : (widget.hintText ??
                                      "O que está em sua mente?"),
                            hintStyle: TextStyle(
                              color:
                                  (isDepleted
                                          ? context.colors.warningPrimary
                                          : context.colors.onSurface)
                                      .withValues(alpha: 0.3),
                              fontStyle: FontStyle.italic,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _SendButton(
                      isActive: isDepleted || _hasText,
                      isDepleted: isDepleted,
                      onPressed: _handleSend,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SendButton extends StatefulWidget {
  final bool isActive;
  final bool isDepleted;
  final VoidCallback onPressed;

  const _SendButton({
    required this.isActive,
    required this.isDepleted,
    required this.onPressed,
  });

  @override
  State<_SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<_SendButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.isActive
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapCancel: widget.isActive
          ? () => setState(() => _isPressed = false)
          : null,
      onTap: widget.isActive
          ? () {
              setState(() => _isPressed = false);
              HapticHelper.lightImpact();
              widget.onPressed();
            }
          : null,
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: widget.isActive && !widget.isDepleted
                ? LinearGradient(
                    colors: [
                      context.colors.accentPrimary,
                      context.colors.accentSecondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : (widget.isDepleted
                      ? LinearGradient(
                          colors: [
                            context.colors.warningPrimary,
                            context.colors.warningSecondary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null),
            color: widget.isActive
                ? null
                : context.colors.surfaceOverlay,
            boxShadow: widget.isActive
                ? [
                    BoxShadow(
                      color:
                          (widget.isDepleted
                                  ? context.colors.warningPrimary
                                  : context.colors.accentPrimary)
                              .withValues(alpha: 0.4),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child:
              Icon(
                    widget.isDepleted
                        ? PhosphorIconsBold.lockKey
                        : PhosphorIconsBold.arrowUp,
                    color: widget.isActive
                        ? (widget.isDepleted
                              ? context.colors.onSurface
                              : context.colors.background)
                        : context.colors.onSurface.withValues(alpha: 0.3),
                    size: 24,
                  )
                  .animate(target: widget.isActive ? 1 : 0)
                  .scale(end: const Offset(1.1, 1.1), duration: 200.ms)
                  .tint(color: context.colors.onSurface, end: 0.2),
        ),
      ),
    );
  }
}
