import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/widgets/aether_sparkle_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/widgets/ethereal_button.dart';

class PlanFeature {
  final IconData icon;
  final String text;
  const PlanFeature(this.icon, this.text);
}

class SubscriptionModal extends StatefulWidget {
  final String currentPlan;
  final String? highlightPlan;

  const SubscriptionModal({
    super.key,
    required this.currentPlan,
    this.highlightPlan,
  });

  @override
  State<SubscriptionModal> createState() => _SubscriptionModalState();
}

class _SubscriptionModalState extends State<SubscriptionModal> {
  final ScrollController _scrollController = ScrollController();
  final _despertarKey = GlobalKey();
  final _astralKey = GlobalKey();
  final _singularidadeKey = GlobalKey();

  String get _normalizedCurrentPlan => widget.currentPlan.toLowerCase();

  @override
  void initState() {
    super.initState();
    if (widget.highlightPlan != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final keyMap = {
          'despertar': _despertarKey,
          'free': _despertarKey,
          'astral': _astralKey,
          'pro': _astralKey,
          'singularidade': _singularidadeKey,
          'ultra': _singularidadeKey,
        };
        final targetKey = keyMap[widget.highlightPlan!.toLowerCase()];
        if (targetKey?.currentContext != null) {
          Scrollable.ensureVisible(
            targetKey!.currentContext!,
            alignment: 0.3,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedHighlightPlan = widget.highlightPlan?.toLowerCase();

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          Positioned(
                top: -50,
                right: -100,
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        context.colors.accentPrimary.withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                      stops: const [0.1, 1.0],
                    ),
                  ),
                ),
              )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                duration: 5000.ms,
                begin: const Offset(0.9, 0.9),
                end: const Offset(1.1, 1.1),
                curve: Curves.easeInOutSine,
              ),

          Positioned(
                bottom: -50,
                left: -100,
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        context.colors.accentSecondary.withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                      stops: const [0.1, 1.0],
                    ),
                  ),
                ),
              )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                duration: 6000.ms,
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.2, 1.2),
                curve: Curves.easeInOutSine,
              ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 24, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          PhosphorIconsRegular.x,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: AetherSparkleIcon(
                            color: context.colors.accentPrimary,
                            size: 40,
                          ),
                        ).animate().scale(
                          duration: 600.ms,
                          curve: Curves.easeOutBack,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Evolua sua Jornada",
                          textAlign: TextAlign.center,
                          style: context.typography.h1,
                        ).animate().fade().slideY(begin: 0.2),
                        const SizedBox(height: 8),
                        Text(
                          "Escolha o plano ideal para aprofundar seu autoconhecimento com a Nyx.",
                          textAlign: TextAlign.center,
                          style: context.typography.body.copyWith(
                            color: context.colors.textSecondary,
                            fontSize: 16,
                          ),
                        ).animate(delay: 100.ms).fade().slideY(begin: 0.2),

                        const SizedBox(height: 32),

                        _buildPlanCard(
                          key: _despertarKey,
                          title: "Despertar",
                          price: "Gratuito",
                          description: "O inicio da sua jornada cósmica.",
                          icon: PhosphorIconsLight.star,
                          color: context.colors.textSecondary,
                          isCurrent:
                              _normalizedCurrentPlan == 'free' ||
                              _normalizedCurrentPlan == 'despertar',
                          isHighlighted:
                              normalizedHighlightPlan == 'despertar' ||
                              normalizedHighlightPlan == 'free',
                          features: [
                            PlanFeature(
                              PhosphorIconsLight.sparkle,
                              "Essência da Nyx: Seu guia inicial de autodescoberta",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.bookOpen,
                              "Registros Akáshicos: Armazenamento fundamental do seu progresso",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.batteryFull,
                              "Energia Diária: 5 sincronizações para momentos de clareza",
                            ),
                          ],
                          onSelect: () => _handlePlanSelection("free"),
                          delay: 200,
                        ),
                        const SizedBox(height: 16),

                        _buildPlanCard(
                          key: _astralKey,
                          title: "Fase Astral",
                          price: "R\$ 19,90 / mês",
                          description: "Mergulhe nas profundezas do seu ser.",
                          icon: PhosphorIconsLight.planet,
                          color: context.colors.accentSecondary,
                          isCurrent:
                              _normalizedCurrentPlan == 'astral' ||
                              _normalizedCurrentPlan == 'pro',
                          isHighlighted:
                              normalizedHighlightPlan == 'astral' ||
                              normalizedHighlightPlan == 'pro',
                          isPopular: true,
                          features: [
                            PlanFeature(
                              PhosphorIconsLight.infinity,
                              "Fluxo Cósmico Ilimitado: Reflexões profundas sem interrupções",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.mapTrifold,
                              "Cartografia Astral: Padrões e mapas visuais da sua evolução",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.brain,
                              "Memória Expansiva da Nyx: Retenção absoluta do seu histórico",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.sun,
                              "Insights Solares: Recomendações proativas para seu bem-estar",
                            ),
                          ],
                          onSelect: () => _handlePlanSelection("astral"),
                          delay: 300,
                        ),
                        const SizedBox(height: 16),

                        _buildPlanCard(
                          key: _singularidadeKey,
                          title: "Singularidade",
                          price: "R\$ 49,90 / mês",
                          description: "Conexão total e acesso antecipado.",
                          icon: PhosphorIconsLight.sparkle,
                          color: context.colors.accentPrimary,
                          isCurrent:
                              _normalizedCurrentPlan == 'singularidade' ||
                              _normalizedCurrentPlan == 'ultra',
                          isHighlighted:
                              normalizedHighlightPlan == 'singularidade' ||
                              normalizedHighlightPlan == 'ultra',
                          isUltra: true,
                          features: [
                            PlanFeature(
                              PhosphorIconsLight.cpu,
                              "Integração Neural (Beta): Acesso aos super-modelos exclusivos de IA",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.trendUp,
                              "Previsão Quântica: Análises preditivas do seu estado futuro",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.shieldStar,
                              "Santuário Intocado: Privacidade avançada com criptografia máxima",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.magicWand,
                              "Aura Exclusiva: Emblemas estelares e estética VIP no perfil",
                            ),
                            PlanFeature(
                              PhosphorIconsLight.headset,
                              "Canal Direto: Prioridade máxima e acesso VIP aos criadores",
                            ),
                          ],
                          onSelect: () => _handlePlanSelection("singularidade"),
                          delay: 400,
                        ),

                        const SizedBox(height: 32),
                      ],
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

  Widget _buildPlanCard({
    Key? key,
    required String title,
    required String price,
    required String description,
    required IconData icon,
    required Color color,
    required bool isCurrent,
    required bool isHighlighted,
    bool isPopular = false,
    bool isUltra = false,
    required List<PlanFeature> features,
    required VoidCallback onSelect,
    required int delay,
  }) {
    Widget cardContent = Container(
      decoration: BoxDecoration(
        color: context.colors.bentoBackground.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(
          (isUltra || isPopular) && !isCurrent ? 23 : 24,
        ),
        border: (isUltra || isPopular) && !isCurrent
            ? null
            : Border.all(
                color: isCurrent
                    ? color.withValues(alpha: 0.5)
                    : context.colors.bentoBorder,
                width: isCurrent ? 2 : 1,
              ),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : isHighlighted
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.2),
                  blurRadius: 25,
                  spreadRadius: 4,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          (isUltra || isPopular) && !isCurrent ? 23 : 24,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: color, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: context.typography.h2.copyWith(color: color),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: context.typography.body.copyWith(
                      color: context.colors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    price,
                    style: context.typography.h1.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 24),

                  ...features.map(
                    (feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            feature.icon,
                            color: color.withValues(alpha: 0.8),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              feature.text,
                              style: context.typography.body.copyWith(
                                fontSize: 14,
                                color: context.colors.textPrimary.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  EtherealButton(
                    onTap: isCurrent ? () {} : onSelect,
                    text: isCurrent ? "Plano Atual" : "Selecionar $title",
                    variant: isCurrent
                        ? EtherealButtonVariant.secondary
                        : EtherealButtonVariant.primary,
                  ),
                ],
              ),
            ),

            if (isPopular)
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.accentSecondary.withValues(
                      alpha: 0.2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: context.colors.accentSecondary.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                  child: Text(
                    "Recomendado",
                    style: context.typography.caption.copyWith(
                      color: context.colors.accentSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (isUltra && !isCurrent) {
      cardContent =
          Stack(
                children: [
                  Positioned.fill(
                    child:
                        Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: context.colors.accentPrimary
                                        .withValues(alpha: 0.15),
                                    blurRadius: 20,
                                    spreadRadius: -2,
                                  ),
                                  BoxShadow(
                                    color: context.colors.accentSecondary
                                        .withValues(alpha: 0.1),
                                    blurRadius: 30,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .fade(begin: 0.6, end: 1.0, duration: 1500.ms),
                  ),

                  cardContent,

                  Positioned.fill(
                    child: IgnorePointer(
                      child:
                          Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: context.colors.accentPrimary
                                        .withValues(alpha: 0.3),
                                    width: 2,
                                  ),
                                ),
                              )
                              .animate(onPlay: (c) => c.repeat())
                              .shimmer(
                                duration: 2000.ms,
                                color: Colors.white,
                                angle: 1.2,
                                size: 2,
                              ),
                    ),
                  ),
                ],
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(
                begin: 1.0,
                end: 1.015,
                duration: 1500.ms,
                curve: Curves.easeInOutSine,
              );
    } else if (isPopular && !isCurrent) {
      cardContent = Stack(
        children: [
          cardContent,

          Positioned.fill(
            child: IgnorePointer(
              child:
                  Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: context.colors.accentSecondary.withValues(
                              alpha: 0.2,
                            ),
                            width: 1,
                          ),
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat())
                      .shimmer(
                        duration: 4000.ms,
                        color: Colors.white.withValues(alpha: 0.3),
                        angle: 1.2,
                      ),
            ),
          ),
        ],
      );
    }

    return KeyedSubtree(
      key: key,
      child: cardContent.animate(delay: delay.ms).fade().slideY(begin: 0.1),
    );
  }

  void _handlePlanSelection(String planId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Simulando assinatura do plano: \$planId",
          style: context.typography.body.copyWith(
            color: context.colors.background,
          ),
        ),
        backgroundColor: context.colors.accentPrimary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
