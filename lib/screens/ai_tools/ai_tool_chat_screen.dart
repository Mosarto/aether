import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/data/models/tool_config.dart';
import 'package:aether/data/providers/ai_tools_provider.dart';
import 'package:aether/screens/ai_tools/widgets/tool_cosmic_background.dart';
import 'package:aether/screens/ai_tools/widgets/tool_mini_orb.dart';
import 'package:aether/screens/chat/widgets/ethereal_chat_input.dart';
import 'package:aether/screens/chat/widgets/paywall_modal.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/utils/haptic_helper.dart';

class AiToolChatScreen extends StatefulWidget {
  final ToolConfig toolConfig;

  const AiToolChatScreen({super.key, required this.toolConfig});

  @override
  State<AiToolChatScreen> createState() => _AiToolChatScreenState();
}

class _AiToolChatScreenState extends State<AiToolChatScreen>
    with SingleTickerProviderStateMixin {
  late final AiToolsProvider _provider;
  late final AnimationController _bubblePulseController;
  final List<Map<String, String>> _messages = [];
  bool _isChatActive = false;
  bool _isPaywallOpen = false;

  @override
  void initState() {
    super.initState();
    _provider = AiToolsProvider();
    _provider.addListener(_onProviderChange);

    _bubblePulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bubblePulseController.dispose();
    _provider.removeListener(_onProviderChange);
    _provider.dispose();
    super.dispose();
  }

  void _showPaywall() {
    if (_isPaywallOpen) return;
    _isPaywallOpen = true;
    FocusScope.of(context).unfocus();
    Navigator.of(context)
        .push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const PaywallModal(),
            transitionsBuilder: (context, a, secondaryAnimation, child) =>
                FadeTransition(opacity: a, child: child),
          ),
        )
        .then((_) => _isPaywallOpen = false);
  }

  void _onProviderChange() {
    if (!mounted) return;

    if (_provider.quotaExceeded) {
      _provider.quotaExceeded = false;
      _showPaywall();
    }

    if (_provider.error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_provider.error!)));
      _provider.error = null;
    }

    String? aiResponse;
    if (_provider.dreamResult != null) {
      aiResponse = _provider.dreamResult!.snippet;
      _provider.dreamResult = null;
    } else if (_provider.stoicResult != null) {
      aiResponse = _provider.stoicResult!.snippet;
      _provider.stoicResult = null;
    } else if (_provider.auraResult != null) {
      aiResponse = _provider.auraResult!.snippet;
      _provider.auraResult = null;
    } else if (_provider.synchronicityResult != null) {
      aiResponse = _provider.synchronicityResult!.snippet;
      _provider.synchronicityResult = null;
    }

    if (aiResponse != null) {
      setState(() {
        _isChatActive = true;
        _messages.add({'role': 'ai', 'content': aiResponse!});
      });
    } else {
      setState(() {});
    }
  }

  bool get _isLoading =>
      _provider.isLoadingDream ||
      _provider.isLoadingStoic ||
      _provider.isLoadingAura ||
      _provider.isLoadingSynchronicity;

  void _handleSend(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    HapticHelper.lightImpact();

    setState(() {
      _messages.add({'role': 'user', 'content': trimmed});
    });

    switch (widget.toolConfig.toolType) {
      case 'dream':
        _provider.analyzeDream(trimmed);
        break;
      case 'stoic':
        _provider.getStoicAdvice(trimmed);
        break;
      case 'aura':
        _provider.readAura(trimmed);
        break;
      case 'sync':
        _provider.getSynchronicity(trimmed);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: ToolCosmicBackground(
              cosmicIdentity: widget.toolConfig.cosmicIdentity,
              primaryColor: widget.toolConfig.accentColor,
              secondaryColor: widget.toolConfig.secondaryColor,
              isThinking: _isLoading,
              isChatActive: _isChatActive,
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return _buildAiBubble("...", isLoading: true);
                      }
                      final msg = _messages[index];
                      final isUser = msg['role'] == 'user';
                      final bubble = isUser
                          ? _buildUserBubble(msg['content']!)
                          : _buildAiBubble(msg['content']!);

                      return bubble
                          .animate()
                          .fade(duration: 800.ms)
                          .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 800.ms,
                            curve: Curves.easeOutQuart,
                          );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: EtherealChatInput(
                      onSend: _handleSend,
                      hasMessages: _messages.isNotEmpty,
                      hintText: widget.toolConfig.hintText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final headerSurface = Color.alphaBlend(
      widget.toolConfig.accentColor.withValues(alpha: 0.08),
      context.colors.bentoBackground.withValues(alpha: 0.92),
    );
    final headerBorder = Color.lerp(
      context.colors.bentoBorder,
      widget.toolConfig.accentColor,
      0.45,
    )!;
    final headerPrimary = Color.lerp(
      context.colors.onSurface,
      widget.toolConfig.accentColor,
      0.72,
    )!;
    final headerSecondary = Color.lerp(
      context.colors.textSecondary,
      widget.toolConfig.secondaryColor,
      0.40,
    )!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  widget.toolConfig.accentColor.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
                radius: 3.0,
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: headerSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: headerBorder.withValues(alpha: 0.32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.toolConfig.accentColor.withValues(alpha: 0.08),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticHelper.lightImpact();
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          PhosphorIconsRegular.arrowLeft,
                          color: headerPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ToolMiniOrb(
                      cosmicIdentity: widget.toolConfig.cosmicIdentity,
                      primaryColor: widget.toolConfig.accentColor,
                      secondaryColor: widget.toolConfig.secondaryColor,
                      isThinking: _isLoading,
                      isChatActive: _isChatActive,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.toolConfig.displayName,
                            style: context.typography.h2.copyWith(
                              color: headerPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.toolConfig.description,
                            style: context.typography.caption.copyWith(
                              color: headerSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBubble(String text) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.bentoBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.colors.surfaceOverlay),
        ),
        child: Text(text, style: context.typography.body),
      ),
    );
  }

  Widget _buildAiBubble(String text, {bool isLoading = false}) {
    Widget content = Text(text, style: context.typography.body);

    if (isLoading) {
      content = content
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            duration: 1200.ms,
            color: widget.toolConfig.accentColor.withValues(alpha: 0.5),
          );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: AnimatedBuilder(
        animation: _bubblePulseController,
        builder: (context, child) {
          final pulseValue = _bubblePulseController.value;
          final borderAlpha = 0.1 + (pulseValue * 0.25);
          final glowAlpha = 0.05 + (pulseValue * 0.15);

          return ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.toolConfig.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: widget.toolConfig.accentColor.withValues(
                      alpha: borderAlpha,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.toolConfig.accentColor.withValues(
                        alpha: glowAlpha,
                      ),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          );
        },
        child: content,
      ),
    );
  }
}
