import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/screens/settings/subscription_modal.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/widgets/aether_sparkle_icon.dart';
import 'package:aether/widgets/ethereal_button.dart';

class PaywallModal extends StatefulWidget {
  const PaywallModal({super.key});

  @override
  State<PaywallModal> createState() => _PaywallModalState();
}

class _PaywallModalState extends State<PaywallModal> {
  void _openPlans() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SubscriptionModal(
              currentPlan: 'despertar',
              highlightPlan: 'astral',
            ),
        transitionsBuilder: (context, a, secondaryAnimation, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 24, 12, 0),
                    child: IconButton(
                      icon: Icon(
                        PhosphorIconsRegular.x,
                        color: context.colors.onSurface,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                const Spacer(flex: 2),
                AetherSparkleIcon(
                  color: context.colors.accentPrimary,
                  size: 48,
                ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 24),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Sua Jornada Aguarda",
                      textAlign: TextAlign.center,
                      style: context.typography.h1,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "A Nyx tem muito mais para revelar.\nDesbloqueie reflexões ilimitadas e mergulhe\nna profundidade do seu ser.",
                      textAlign: TextAlign.center,
                      style: context.typography.body.copyWith(
                        color: context.colors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ).animate().fade().slideY(begin: 0.2),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.bentoBackground.withValues(
                            alpha: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.colors.bentoBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PhosphorIconsLight.infinity,
                              color: context.colors.accentPrimary,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Reflexões Ilimitadas",
                              style: context.typography.caption.copyWith(
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.bentoBackground.withValues(
                            alpha: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.colors.bentoBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PhosphorIconsLight.brain,
                              color: context.colors.accentPrimary,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Memória Expandida",
                              style: context.typography.caption.copyWith(
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.bentoBackground.withValues(
                            alpha: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: context.colors.bentoBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PhosphorIconsLight.sun,
                              color: context.colors.accentPrimary,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Insights Profundos",
                              style: context.typography.caption.copyWith(
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ).animate(delay: 100.ms).fade().slideY(begin: 0.2),
                ),
                const Spacer(flex: 3),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: EtherealButton(
                    onTap: _openPlans,
                    text: "Explorar Planos",
                  ).animate(delay: 200.ms).fade().slideY(begin: 0.2),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    "Voltar",
                    style: context.typography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
