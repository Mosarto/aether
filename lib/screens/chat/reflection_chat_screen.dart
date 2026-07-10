import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aether/data/models/chat_message.dart';
import 'package:aether/data/providers/chat_provider.dart';
import 'package:aether/screens/chat/widgets/ai_message_bubble.dart';
import 'package:aether/screens/chat/widgets/chat_background.dart';
import 'package:aether/screens/chat/widgets/chat_header.dart';
import 'package:aether/screens/chat/widgets/chat_startup_chips.dart';
import 'package:aether/screens/chat/widgets/ethereal_chat_input.dart';
import 'package:aether/screens/chat/widgets/paywall_modal.dart';
import 'package:aether/screens/chat/widgets/user_message_bubble.dart';
import 'package:aether/screens/history/history_view.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/widgets/orb_section.dart';

class ReflectionChatScreen extends StatefulWidget {
  final double initialRotation;
  final String? sessionId;

  const ReflectionChatScreen({
    super.key,
    this.initialRotation = 0.0,
    this.sessionId,
  });

  @override
  State<ReflectionChatScreen> createState() => _ReflectionChatScreenState();
}

class _ReflectionChatScreenState extends State<ReflectionChatScreen> {
  late ChatProvider _chatProvider;
  final Set<String> _seenMessageKeys = <String>{};
  bool _seededHistoryMessages = false;
  bool _isPaywallOpen = false;
  bool _chipsHidden = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _chatProvider = ChatProvider(user?.uid ?? 'guest');
    _chatProvider.addListener(_onProviderChanged);
    if (widget.sessionId != null) {
      _chatProvider.loadSession(widget.sessionId!);
    }

    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(() {
          _chipsHidden = prefs.getBool('nyx_chips_shown') ?? false;
        });
      }
    });
  }

  void _onProviderChanged() {
    if (!mounted) return;

    final messages = _chatProvider.messages;
    if (!_seededHistoryMessages &&
        widget.sessionId != null &&
        messages.isNotEmpty) {
      _seenMessageKeys.addAll(messages.map(_messageKey));
      _seededHistoryMessages = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _seenMessageKeys.addAll(messages.map(_messageKey));
    });

    setState(() {});
  }

  String _messageKey(ChatMessage message) {
    final timestamp = message.timestamp.microsecondsSinceEpoch;
    return '${message.role}\u0000$timestamp\u0000${message.content}';
  }

  @override
  void dispose() {
    _chatProvider.removeListener(_onProviderChanged);
    _chatProvider.dispose();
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

  void _handleSend(String message) async {
    if (message.isEmpty) {
      _showPaywall();
      return;
    }

    if (!_chipsHidden) {
      SharedPreferences.getInstance().then((prefs) {
        prefs.setBool('nyx_chips_shown', true);
      });
      setState(() => _chipsHidden = true);
    }

    await _chatProvider.sendMessage(message);

    if (!mounted) return;

    if (_chatProvider.quotaExceeded) {
      _showPaywall();
    } else if (_chatProvider.error != null) {
      final errorText = _chatProvider.error == 'timeout'
          ? 'A conexão demorou demais. Tente novamente.'
          : 'Erro na conexão cósmica. Tente novamente.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorText),
          backgroundColor: context.colors.bentoBackground,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMessages = _chatProvider.messages.isNotEmpty;
    final bool isThinking = _chatProvider.isThinking;
    final messages = _chatProvider.messages;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          Positioned.fill(child: ChatBackground(isActive: hasMessages)),

          Align(
            alignment: Alignment.center,
            child: _ChatOrbTransition(
              isChatActive: hasMessages,
              isThinking: isThinking,
              initialRotation: widget.initialRotation,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                ChatHeader(
                  title: "Nyx",
                  subtitle: hasMessages
                      ? "Aura conectada"
                      : "Pronta para escutar",
                  isThinking: isThinking,
                  onBack: () => Navigator.of(context).pop(),
                  onViewHistory: hasMessages
                      ? null
                      : () {
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              pageBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                  ) => Scaffold(
                                    backgroundColor: context.colors.background,
                                    body: const SafeArea(child: HistoryView()),
                                  ),
                              transitionsBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) => FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                            ),
                          );
                        },
                ),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final messageKey = _messageKey(msg);
                      final isSeenMessage = _seenMessageKeys.contains(
                        messageKey,
                      );
                      if (msg.isAi) {
                        final isNewest = index == messages.length - 1;
                        return AiMessageBubble(
                          key: ValueKey(messageKey),
                          text: msg.content,
                          isTyping: isNewest && !isThinking && !isSeenMessage,
                        );
                      } else {
                        return UserMessageBubble(
                          key: ValueKey(messageKey),
                          text: msg.content,
                          animate: !isSeenMessage,
                        );
                      }
                    },
                  ),
                ),

                AnimatedOpacity(
                  duration: const Duration(milliseconds: 400),
                  opacity: (hasMessages || _chipsHidden) ? 0.0 : 1.0,
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeInOutCubic,
                    alignment: Alignment.bottomCenter,
                    child: (hasMessages || _chipsHidden)
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            child: ChatStartupChips(onSelectTopic: _handleSend),
                          ),
                  ),
                ),

                EtherealChatInput(
                  onSend: _handleSend,
                  hasMessages: hasMessages,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatOrbTransition extends StatefulWidget {
  final bool isChatActive;
  final bool isThinking;
  final double initialRotation;

  const _ChatOrbTransition({
    required this.isChatActive,
    required this.isThinking,
    required this.initialRotation,
  });

  @override
  State<_ChatOrbTransition> createState() => _ChatOrbTransitionState();
}

class _ChatOrbTransitionState extends State<_ChatOrbTransition>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _morphController;
  late AnimationController _chatModeController;
  late AnimationController _thinkingController;
  late Animation<double> _morphCurve;

  static const double _dashRotX = 0.15;
  static const double _dashRotZ = -0.08;

  static const double _chatRotX = 0.5;
  static const double _chatRotZ = 0.6;

  static const double _chatScale = 2.0;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 90),
      value: widget.initialRotation,
    )..repeat();

    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _morphCurve = CurvedAnimation(
      parent: _morphController,
      curve: Curves.easeInOutCubic,
    );

    _chatModeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _thinkingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 850), () {
        if (mounted) _morphController.forward();
      });
    });
  }

  @override
  void didUpdateWidget(_ChatOrbTransition oldWidget) {
    if (widget.isChatActive && !oldWidget.isChatActive) {
      _chatModeController.forward();
    }

    if (widget.isThinking && !oldWidget.isThinking) {
      _thinkingController.animateTo(
        1.0,
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeOut,
      );
    } else if (!widget.isThinking && oldWidget.isThinking) {
      _thinkingController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 2000),
        curve: Curves.easeOut,
      );
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _morphController.dispose();
    _chatModeController.dispose();
    _thinkingController.dispose();
    super.dispose();
  }

  double? _lastOrbSize;
  List<ParticleBase>? _cachedParticles;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double orbSize = (screenWidth * 0.55).clamp(150.0, 300.0);
    final coreRadius = orbSize * 0.22;

    if (_lastOrbSize != orbSize) {
      _lastOrbSize = orbSize;
      _cachedParticles = CelestialOrbPainter.generateParticles(
        coreRadius,
        context.colors,
      );
    }

    final painter = CelestialOrbPainter.chat(
      rotationAnimation: _rotationController,
      thinkingAnimation: _thinkingController,
      morphAnimation: _morphCurve,
      chatModeAnimation: _chatModeController,
      repaint: Listenable.merge([
        _rotationController,
        _thinkingController,
        _morphController,
        _chatModeController,
      ]),
      baseParticles: _cachedParticles!,
      colors: context.colors,
    );

    final innerPaint = CustomPaint(
      painter: painter,
      size: Size(orbSize, orbSize),
    );

    return Hero(
      tag: 'celestial_orb',
      child: AnimatedBuilder(
        animation: Listenable.merge([_morphController, _chatModeController]),
        child: innerPaint,
        builder: (context, child) {
          final chatModeValue = Curves.easeInOutCubic.transform(
            _chatModeController.value,
          );
          final backgroundScale = 1.0 - (chatModeValue * 0.25);
          final opacity = 1.0 - (chatModeValue * 0.65);
          final m = _morphCurve.value;
          final currentRotX = _dashRotX + (_chatRotX - _dashRotX) * m;
          final currentRotZ = _dashRotZ + (_chatRotZ - _dashRotZ) * m;
          final currentScale = 1.0 + (_chatScale - 1.0) * m;

          return Opacity(
            opacity: opacity,
            child: Transform.scale(
              scale: backgroundScale * currentScale,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..rotateX(currentRotX)
                  ..rotateZ(currentRotZ),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}
