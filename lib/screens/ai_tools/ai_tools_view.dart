import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import 'package:aether/data/models/tool_config.dart';
import 'package:aether/screens/ai_tools/ai_tool_chat_screen.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/utils/haptic_helper.dart';
import 'package:aether/widgets/bento_card.dart';

class AiToolsView extends StatefulWidget {
  const AiToolsView({super.key});

  @override
  State<AiToolsView> createState() => _AiToolsViewState();
}

class _AiToolsViewState extends State<AiToolsView> {
  static const List<_ToolInfo> _toolInfos = [
    _ToolInfo(
      icon: PhosphorIconsRegular.sun,
      title: 'Analisar meu dia',
      summary: 'Transforma acontecimentos do dia em uma leitura guiada.',
      details:
          'Use quando quiser organizar o que sentiu, entender padrões emocionais e sair com uma reflexão mais clara do seu momento.',
      accentColor: Color(0xFFE6D5B8),
    ),
    _ToolInfo(
      icon: PhosphorIconsRegular.moonStars,
      title: 'Decodificar Sonho',
      summary: 'Lê símbolos e tensões do subconsciente.',
      details:
          'Serve para explorar imagens recorrentes, símbolos estranhos e emoções que apareceram durante o sono.',
      accentColor: Color(0xFF7DE2D1),
    ),
    _ToolInfo(
      icon: PhosphorIconsRegular.shieldCheck,
      title: 'Conselho Estóico',
      summary: 'Traduz um dilema em orientação prática e mais firme.',
      details:
          'Bom para momentos de decisão, ansiedade, disciplina e situações em que você precisa de perspectiva e autocontrole.',
      accentColor: Color(0xFFB8C4E6),
    ),
    _ToolInfo(
      icon: PhosphorIconsRegular.circleNotch,
      title: 'Sincronicidade',
      summary: 'Ajuda a interpretar coincidências e padrões improváveis.',
      details:
          'Use quando eventos começam a se repetir, conexões parecem surgir do nada ou algo está chamando sua atenção com insistência.',
      accentColor: Color(0xFF00E5FF),
    ),
    _ToolInfo(
      icon: PhosphorIconsRegular.magicWand,
      title: 'Leitura de Aura',
      summary: 'Lê o estado energético e emocional do agora.',
      details:
          'Ideal para check-ins rápidos sobre seu clima interno, presença, exaustão, expansão ou ruído emocional.',
      accentColor: Color(0xFFFFD740),
    ),
  ];

  void _openTool(ToolConfig config) {
    HapticHelper.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AiToolChatScreen(toolConfig: config),
        transitionsBuilder: (context, a, secondaryAnimation, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  void _showToolsGuide() {
    HapticHelper.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AiToolsGuideSheet(toolInfos: _toolInfos),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: double.infinity),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  "O Grimoire",
                  style: context.typography.h1.copyWith(fontSize: 28),
                ),
              ),
              _InfoButton(onTap: _showToolsGuide),
            ],
          ).animate().fade().slideY(begin: -0.1),
          const SizedBox(height: 8),
          Text(
            "Canalize energias específicas para iluminar sua jornada.",
            style: context.typography.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ).animate(delay: 100.ms).fade().slideY(begin: -0.1),
          const SizedBox(height: 24),
          LayoutGrid(
            columnSizes: [1.fr, 1.fr],
            rowSizes: [140.px, 75.px, 75.px, 75.px, 75.px, 75.px],
            columnGap: 16,
            rowGap: 16,
            children: [
              _HeroToolCard(
                icon: PhosphorIconsRegular.sun,
                title: "Analisar meu dia",
                description:
                    "Sincronize sua energia diária com uma reflexão guiada pelos astros e intuição.",
                onTap: () => _openTool(
                  const ToolConfig(
                    toolType: 'dream',
                    displayName: 'Analisar meu dia',
                    description: 'Reflexão guiada pelos astros',
                    icon: PhosphorIconsRegular.sun,
                    accentColor: Color(0xFFE6D5B8),
                    secondaryColor: Color(0xFFFF6B35),
                    cosmicIdentity: 'solar_corona',
                    hintText: 'Descreva como foi seu dia...',
                  ),
                ),
              ).withGridPlacement(columnStart: 0, columnSpan: 2, rowStart: 0),

              _ToolCardMoonPhase(
                icon: PhosphorIconsRegular.moonStars,
                title: "Decodificar Sonho",
                description: "Sinais ocultos do subconsciente",
                onTap: () => _openTool(
                  const ToolConfig(
                    toolType: 'dream',
                    displayName: 'Decodificar Sonho',
                    description: 'Sinais ocultos do subconsciente',
                    icon: PhosphorIconsRegular.moonStars,
                    accentColor: Color(0xFF7DE2D1),
                    secondaryColor: Color(0xFF8B9CF7),
                    cosmicIdentity: 'lunar_nebula',
                    hintText: 'Descreva seu sonho em detalhes...',
                  ),
                ),
              ).withGridPlacement(
                columnStart: 0,
                columnSpan: 1,
                rowStart: 1,
                rowSpan: 3,
              ),

              _ToolCardStoic(
                icon: PhosphorIconsRegular.shieldCheck,
                title: "Conselho Estóico",
                description: "Sabedoria ancestral aplicada",
                onTap: () => _openTool(
                  const ToolConfig(
                    toolType: 'stoic',
                    displayName: 'Conselho Estóico',
                    description: 'Sabedoria ancestral aplicada',
                    icon: PhosphorIconsRegular.shieldCheck,
                    accentColor: Color(0xFFB8C4E6),
                    secondaryColor: Color(0xFFE8E8F0),
                    cosmicIdentity: 'marble_cosmos',
                    hintText: 'Qual situação deseja refletir?',
                  ),
                ),
              ).withGridPlacement(
                columnStart: 1,
                columnSpan: 1,
                rowStart: 1,
                rowSpan: 2,
              ),

              _ToolCardSync(
                icon: PhosphorIconsRegular.circleNotch,
                title: "Sincronicidade",
                description: "Padrões no caos",
                accentColor: const Color(0xFF00E5FF),
                onTap: () => _openTool(
                  const ToolConfig(
                    toolType: 'sync',
                    displayName: 'Sincronicidade',
                    description: 'Padrões no caos',
                    icon: PhosphorIconsRegular.circleNotch,
                    accentColor: Color(0xFF00E5FF),
                    secondaryColor: Color(0xFFB494E8),
                    cosmicIdentity: 'quantum_field',
                    hintText: 'Descreva o padrão que você percebeu...',
                  ),
                ),
              ).withGridPlacement(
                columnStart: 0,
                columnSpan: 1,
                rowStart: 4,
                rowSpan: 2,
              ),

              _ToolCardAura(
                title: "Leitura de Aura",
                description: "Energia do momento presente",
                accentColor: const Color(0xFFFFD740),
                onTap: () => _openTool(
                  const ToolConfig(
                    toolType: 'aura',
                    displayName: 'Leitura de Aura',
                    description: 'Energia do momento presente',
                    icon: PhosphorIconsRegular.magicWand,
                    accentColor: Color(0xFFFFD740),
                    secondaryColor: Color(0xFF7CFCB5),
                    cosmicIdentity: 'aurora_borealis',
                    hintText: 'Como você está se sentindo agora?',
                  ),
                ),
              ).withGridPlacement(
                columnStart: 1,
                columnSpan: 1,
                rowStart: 3,
                rowSpan: 3,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolInfo {
  final IconData icon;
  final String title;
  final String summary;
  final String details;
  final Color accentColor;

  const _ToolInfo({
    required this.icon,
    required this.title,
    required this.summary,
    required this.details,
    required this.accentColor,
  });
}

class _InfoButton extends StatefulWidget {
  final VoidCallback onTap;

  const _InfoButton({required this.onTap});

  @override
  State<_InfoButton> createState() => _InfoButtonState();
}

class _InfoButtonState extends State<_InfoButton> {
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
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: context.colors.bentoBackground.withValues(alpha: 0.84),
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.bentoBorder),
            boxShadow: [
              BoxShadow(
                color: context.colors.accentSecondary.withValues(alpha: 0.12),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Icon(
            PhosphorIconsRegular.info,
            color: context.colors.accentSecondary,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _AiToolsGuideSheet extends StatelessWidget {
  final List<_ToolInfo> toolInfos;

  const _AiToolsGuideSheet({required this.toolInfos});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: context.colors.bentoBorder),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.colors.bentoBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.bentoBackground,
                      border: Border.all(color: context.colors.bentoBorder),
                    ),
                    child: Icon(
                      PhosphorIconsRegular.info,
                      color: context.colors.accentSecondary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guia do Grimoire',
                          style: context.typography.h2.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'O que cada ritual faz e quando vale usar.',
                          style: context.typography.body.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: toolInfos.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final tool = toolInfos[index];
                    return _ToolInfoCard(tool: tool);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolInfoCard extends StatelessWidget {
  final _ToolInfo tool;

  const _ToolInfoCard({required this.tool});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.bentoBackground.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Color.lerp(context.colors.bentoBorder, tool.accentColor, 0.35)!,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tool.accentColor.withValues(alpha: 0.12),
              border: Border.all(color: tool.accentColor.withValues(alpha: 0.28)),
            ),
            child: Icon(tool.icon, color: tool.accentColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tool.title, style: context.typography.h2.copyWith(fontSize: 16)),
                const SizedBox(height: 6),
                Text(
                  tool.summary,
                  style: context.typography.caption.copyWith(
                    color: tool.accentColor,
                    letterSpacing: 0.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tool.details,
                  style: context.typography.body.copyWith(
                    fontSize: 14,
                    color: context.colors.textSecondary,
                    height: 1.5,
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

class _HeroToolCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _HeroToolCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  State<_HeroToolCard> createState() => _HeroToolCardState();
}

class _HeroToolCardState extends State<_HeroToolCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      isInteractive: true,
      hasAuroraEffect: true,
      onTap: widget.onTap,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _HeroGlowPainter(_glowController, context.colors),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: context.typography.h2.copyWith(fontSize: 20),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Flexible(
                        child: Text(
                          widget.description,
                          style: context.typography.body.copyWith(
                            fontSize: 14,
                            color: context.colors.textSecondary,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _PulsingOrb(icon: widget.icon),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: 200.ms).fade().slideY(begin: 0.1);
  }
}

/// Glow blur sutil para o hero card — dois blobs com MaskFilter.blur.
/// Sigma 3 = leve, sem saveLayer, zero overhead real.
class _HeroGlowPainter extends CustomPainter {
  final Animation<double> animation;
  final AppThemeColors colors;

  final Paint _glowPaint = Paint()..style = PaintingStyle.fill;

  _HeroGlowPainter(this.animation, this.colors) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final w = size.width;
    final h = size.height;

    // Nebulosa única — gradiente radial grande que cobre o card inteiro.
    // Sem círculos separados visíveis. Um wash de cor suave.
    _glowPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);

    // Wash primário — blob enorme, centro se desloca levemente
    _glowPaint.color = colors.accentPrimary.withValues(alpha: 0.07 + 0.03 * t);
    canvas.drawCircle(
      Offset(w * (0.35 + t * 0.15), h * (0.45 + t * 0.1)),
      w * 0.7,
      _glowPaint,
    );

    // Wash secundário — sobreposto, cria mistura natural
    _glowPaint.color = colors.accentSecondary.withValues(
      alpha: 0.05 + 0.03 * (1 - t),
    );
    canvas.drawCircle(
      Offset(w * (0.6 - t * 0.1), h * (0.55 - t * 0.1)),
      w * 0.6,
      _glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroGlowPainter old) => old.colors != colors;
}

class _PulsingOrb extends StatelessWidget {
  final IconData icon;

  const _PulsingOrb({required this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.colors.accentPrimary.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
              )
              .animate(onPlay: (c) => c.repeat())
              .scale(
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.8, 1.8),
                duration: 5000.ms,
                curve: Curves.easeOutCubic,
              )
              .fade(begin: 0.7, end: 0.0, duration: 5000.ms),
          Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: context.colors.bentoBackground,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.colors.accentPrimary.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.accentPrimary.withValues(
                        alpha: 0.25,
                      ),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    icon,
                    color: context.colors.accentPrimary,
                    size: 28,
                    shadows: [
                      Shadow(
                        color: context.colors.accentPrimary,
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: -3,
                end: 3,
                duration: 5.seconds,
                curve: Curves.easeInOutSine,
              ),
          Positioned(
            top: 2,
            right: 2,
            child:
                Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: context.colors.particleColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: context.colors.particleColor.withValues(
                              alpha: 0.8,
                            ),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: -2, end: 3, duration: 4.seconds)
                    .fade(begin: 0.3, end: 1.0, duration: 3.seconds),
          ),
        ],
      ),
    );
  }
}

class _ToolCardMoonPhase extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ToolCardMoonPhase({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      isInteractive: true,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: _EtherealBackground(color: context.colors.accentSecondary),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: double.infinity),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: context.colors.accentSecondary.withValues(
                        alpha: 0.2,
                      ),
                    ),
                    color: context.colors.accentSecondary.withValues(
                      alpha: 0.05,
                    ),
                  ),
                  child: Center(
                    child:
                        Icon(
                              PhosphorIconsRegular.moonStars,
                              color: context.colors.accentSecondary,
                              size: 24,
                            )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .fade(begin: 0.6, end: 1.0, duration: 3.seconds)
                            .scale(
                              begin: const Offset(0.95, 0.95),
                              end: const Offset(1.05, 1.05),
                              duration: 3.seconds,
                              curve: Curves.easeInOutSine,
                            ),
                  ),
                ),
                const Spacer(),
                Text(
                  title,
                  style: context.typography.h2.copyWith(
                    fontSize: 15,
                    height: 1.2,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                Text(
                  "A lua reflete o oculto. Entenda as mensagens trazidas pelo véu dos sonhos e o que elas revelam sobre seus guias e seu subconsciente.",
                  style: context.typography.caption.copyWith(
                    color: context.colors.textSecondary.withValues(alpha: 0.8),
                    fontSize: 12,
                    height: 1.4,
                  ),
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: 300.ms).fade().slideY(begin: 0.15);
  }
}

class _ToolCardStoic extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ToolCardStoic({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      isInteractive: true,
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: double.infinity),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: context.colors.accentPrimary.withValues(alpha: 0.15),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: context.colors.accentPrimary.withValues(
                              alpha: 0.15,
                            ),
                            blurRadius: 16,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .fade(begin: 0.4, end: 1.0, duration: 3.seconds),
                Icon(
                  icon,
                  color: context.colors.accentPrimary.withValues(alpha: 0.9),
                  size: 24,
                  shadows: [
                    Shadow(
                      color: context.colors.accentPrimary.withValues(
                        alpha: 0.4,
                      ),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: context.typography.h2.copyWith(fontSize: 15, height: 1.2),
            maxLines: 2,
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: context.typography.caption.copyWith(
              color: context.colors.textSecondary.withValues(alpha: 0.6),
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ).animate(delay: 400.ms).fade().slideY(begin: 0.15);
  }
}

class _ToolCardSync extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color accentColor;
  final VoidCallback onTap;

  const _ToolCardSync({
    required this.icon,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      isInteractive: true,
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: double.infinity),
          _SyncSpinner(icon: icon, accentColor: accentColor),
          const SizedBox(height: 16),
          Text(
            title,
            style: context.typography.h2.copyWith(fontSize: 15, height: 1.2),
            maxLines: 2,
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: context.typography.caption.copyWith(
              color: context.colors.textSecondary.withValues(alpha: 0.6),
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ).animate(delay: 500.ms).fade().slideY(begin: 0.15);
  }
}

class _SyncSpinner extends StatefulWidget {
  final IconData icon;
  final Color accentColor;

  const _SyncSpinner({required this.icon, required this.accentColor});
  @override
  State<_SyncSpinner> createState() => _SyncSpinnerState();
}

class _SyncSpinnerState extends State<_SyncSpinner>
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
      width: 48,
      height: 48,
      child: CustomPaint(
        painter: _SyncRingPainter(_controller, widget.accentColor),
        child: Center(
          child: Icon(
            widget.icon,
            color: widget.accentColor.withValues(alpha: 0.85),
            size: 20,
            shadows: [
              Shadow(
                color: widget.accentColor.withValues(alpha: 0.5),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncRingPainter extends CustomPainter {
  final Animation<double> animation;
  final Color accentColor;

  final Paint _paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round;

  _SyncRingPainter(this.animation, this.accentColor) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (int i = 0; i < 3; i++) {
      final startAngle = (animation.value * 2 * pi) + (i * (2 * pi / 3));
      const sweepAngle = pi / 4;
      final opacity = 0.2 + (0.15 * i);

      _paint.color = accentColor.withValues(alpha: opacity);
      canvas.drawArc(rect, startAngle, sweepAngle, false, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SyncRingPainter old) =>
      old.accentColor != accentColor;
}

class _ToolCardAura extends StatelessWidget {
  final String title;
  final String description;
  final Color accentColor;
  final VoidCallback onTap;

  const _ToolCardAura({
    required this.title,
    required this.description,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      isInteractive: true,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: _EtherealBackground(color: accentColor),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: double.infinity),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.2),
                    ),
                    color: accentColor.withValues(alpha: 0.05),
                  ),
                  child: Center(
                    child:
                        Icon(
                              PhosphorIconsRegular.magicWand,
                              color: accentColor,
                              size: 24,
                            )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .fade(begin: 0.6, end: 1.0, duration: 3.seconds)
                            .scale(
                              begin: const Offset(0.95, 0.95),
                              end: const Offset(1.05, 1.05),
                              duration: 3.seconds,
                              curve: Curves.easeInOutSine,
                            ),
                  ),
                ),
                const Spacer(),
                Text(
                  title,
                  style: context.typography.h2.copyWith(
                    fontSize: 15,
                    height: 1.2,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                Text(
                  "Visualize e entenda a cor da sua energia predominante do momento. Identifique em que aspectos os guias estão trabalhando na sua vida.",
                  style: context.typography.caption.copyWith(
                    color: context.colors.textSecondary.withValues(alpha: 0.8),
                    fontSize: 12,
                    height: 1.4,
                  ),
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: 600.ms).fade().slideY(begin: 0.15);
  }
}

class _EtherealBackground extends StatefulWidget {
  final Color color;
  const _EtherealBackground({required this.color});

  @override
  State<_EtherealBackground> createState() => _EtherealBackgroundState();
}

class _EtherealBackgroundState extends State<_EtherealBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _EtherealPainter(_controller, widget.color));
  }
}

class _EtherealPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  final Paint _ringPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  _EtherealPainter(this.animation, this.color) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = const Offset(44, 44);
    final maxRadius = size.height * 1.5;

    for (int i = 0; i < 3; i++) {
      final progress = (animation.value + (i * 0.33)) % 1.0;
      final radius = maxRadius * progress;
      final opacity = (1.0 - progress) * 0.25;

      _ringPaint.color = color.withValues(alpha: opacity);
      canvas.drawCircle(center, radius, _ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EtherealPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
