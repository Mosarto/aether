import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';

class AiMessageBubble extends StatefulWidget {
  final String text;
  final bool isTyping;

  const AiMessageBubble({super.key, required this.text, this.isTyping = false});

  @override
  State<AiMessageBubble> createState() => _AiMessageBubbleState();
}

class _AiMessageBubbleState extends State<AiMessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _typingController;
  late Animation<int> _charCount;
  bool _visible = false;
  bool _animationCompleted = false;

  @override
  void initState() {
    super.initState();

    _typingController = AnimationController(
      vsync: this,
      duration: _computeDuration(widget.text.length),
    );

    _charCount = IntTween(
      begin: 0,
      end: widget.text.length,
    ).animate(_typingController);

    _typingController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _animationCompleted = true);
      }
    });

    if (widget.isTyping) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _visible = true);
          _typingController.forward(from: 0);
        }
      });
    } else {
      
      _visible = true;
      _animationCompleted = true;
    }
  }

  @override
  void didUpdateWidget(AiMessageBubble oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.isTyping && widget.isTyping) {
      if (_animationCompleted) return;
      _typingController.stop();
      _typingController.duration = _computeDuration(widget.text.length);
      setState(() {
        _charCount = IntTween(
          begin: 0,
          end: widget.text.length,
        ).animate(_typingController);
      });
      _typingController.forward(from: 0);
      return;
    }

    if (widget.isTyping && !_animationCompleted &&
        widget.text != oldWidget.text) {
      final currentChars = _charCount.value.clamp(0, widget.text.length);
      _typingController.stop();
      _typingController.duration = _computeDuration(
        widget.text.length - currentChars,
      );
      setState(() {
        _charCount = IntTween(
          begin: currentChars,
          end: widget.text.length,
        ).animate(_typingController);
      });
      _typingController.forward(from: 0);
      return;
    }

    if (!widget.isTyping && oldWidget.isTyping) {
      _typingController.stop();
      setState(() => _animationCompleted = true);
    }
  }

  Duration _computeDuration(int chars) =>
      Duration(milliseconds: (chars * 30).clamp(100, 6000));

  @override
  void dispose() {
    _typingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.04),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 24, right: 48),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: context.colors.accentSecondary.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(24),
              ),
              border: Border.all(
                color: context.colors.accentPrimary.withValues(alpha: 0.15),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.colors.accentPrimary.withValues(alpha: 0.05),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: _animationCompleted
                ? _buildText(widget.text)
                : AnimatedBuilder(
                    animation: _charCount,
                    builder: (context, _) {
                      final end = _charCount.value.clamp(0, widget.text.length);
                      return _buildText(widget.text.substring(0, end));
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildText(String displayText) {
    return Text(
      displayText,
      style: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        color: context.colors.onSurface.withValues(alpha: 0.95),
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0.3,
        fontWeight: FontWeight.w400,
      ),
    );
  }
}
