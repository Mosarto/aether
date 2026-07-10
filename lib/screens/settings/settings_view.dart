import 'package:aether/screens/settings/edit_profile_screen.dart';
import 'package:aether/screens/settings/settings_modals.dart';
import 'package:aether/screens/auth/auth_screen.dart';
import 'package:aether/screens/settings/subscription_modal.dart';
import 'package:aether/data/providers/theme_provider.dart';
import 'package:aether/services/auth_service.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:gap/gap.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/utils/haptic_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/data/models/user_model.dart';
import 'package:aether/data/providers/freemium_service.dart';
import 'package:aether/widgets/aether_sparkle_icon.dart';
import 'package:aether/screens/settings/widgets/user_profile_card.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final FreemiumService _freemiumService = FreemiumService();

  @override
  void initState() {
    super.initState();
    _freemiumService.init();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final userModel = UserModel.fromFirestore(snapshot.data!);
        final isGuest = userModel.isAnonymous;

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Meu Perfil",
                      style: context.typography.h1.copyWith(fontSize: 28),
                    ).animate().fade().slideY(begin: -0.1),
                    const SizedBox(height: 8),
                    Text(
                      "Sua identidade no cosmos digital.",
                      style: context.typography.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ).animate(delay: 100.ms).fade().slideY(begin: -0.1),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    _ProfileHeaderCard(
                      userModel: userModel,
                      isGuest: isGuest,
                    ).animate(delay: 150.ms).fade().slideY(begin: 0.1),
                    const SizedBox(height: 16),

                    if (!isGuest) ...[
                      const UserProfileCard(),
                      const SizedBox(height: 16),
                    ],

                    if (!isGuest)
                      AnimatedBuilder(
                        animation: _freemiumService,
                        builder: (context, _) {
                          return _PlanBentoCard(
                            isGuest: false,
                            tier: userModel.subscriptionTier,
                            creditsRemaining:
                                _freemiumService.remainingMessages,
                          ).animate(delay: 200.ms).fade().slideY(begin: 0.1);
                        },
                      ),
                    if (!isGuest) const SizedBox(height: 24),
                    if (isGuest) const SizedBox(height: 8),

                    LayoutGrid(
                      columnSizes: [1.fr, 1.fr],
                      rowSizes: isGuest
                          ? const [auto, auto, auto, auto]
                          : const [auto, auto, auto, auto, auto],
                      rowGap: 16,
                      columnGap: 16,
                      children: [
                        _buildBentoSettingCard(
                          icon: PhosphorIconsRegular.palette,
                          title: "Tema Visual",
                          subtitle: switch (themeProvider.themeName) {
                            'void' => "Void",
                            'nova' => "Nova",
                            'nebula' => "Nebula",
                            'aurora' => "Aurora",
                            'eclipse' => "Eclipse",
                            'phantom' => "Phantom",
                            'solstice' => "Solstice",
                            _ => "Cyber Ethereal",
                          },
                          delay: 250,
                          onTap: () => showThemeSheet(context),
                        ).withGridPlacement(columnStart: 0, rowStart: 0),
                        _buildBentoSettingCard(
                          icon: PhosphorIconsRegular.bellRinging,
                          title: "Notificações",
                          subtitle: "Ativas",
                          delay: 300,
                          onTap: () => showNotificationsSheet(context),
                        ).withGridPlacement(columnStart: 1, rowStart: 0),
                        _buildBentoWideCard(
                          icon: PhosphorIconsRegular.shieldCheck,
                          title: "Privacidade",
                          subtitle:
                              "Sua mente está segura, controle seus dados",
                          delay: 350,
                          onTap: () => showPrivacySheet(context),
                        ).withGridPlacement(
                          columnStart: 0,
                          columnSpan: 2,
                          rowStart: 1,
                        ),
                        _buildBentoSettingCard(
                          icon: PhosphorIconsRegular.fileText,
                          title: "Termos de Uso",
                          subtitle: "Ler agora",
                          delay: 400,
                          onTap: () => showTermsSheet(context),
                        ).withGridPlacement(columnStart: 0, rowStart: 2),
                        _buildBentoSettingCard(
                          icon: PhosphorIconsRegular.info,
                          title: "Sobre",
                          subtitle: "v1.0.0",
                          delay: 450,
                          onTap: () => showAboutSheet(context),
                        ).withGridPlacement(columnStart: 1, rowStart: 2),
                        _buildBentoWideCard(
                          icon: PhosphorIconsRegular.lifebuoy,
                          title: "Ajuda e Suporte",
                          subtitle: "Precisa falar com nossa equipe?",
                          delay: 500,
                          onTap: () => showHelpSheet(context),
                        ).withGridPlacement(
                          columnStart: 0,
                          columnSpan: 2,
                          rowStart: 3,
                        ),
                        if (!isGuest)
                          _buildBentoWideCard(
                            icon: PhosphorIconsRegular.signOut,
                            title: "Sair da Conta",
                            subtitle:
                                "Você pode entrar novamente a qualquer momento.",
                            delay: 550,
                            isDestructive: true,
                            onTap: () => _showLogoutConfirmation(context),
                          ).withGridPlacement(
                            columnStart: 0,
                            columnSpan: 2,
                            rowStart: 4,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SliverGap(120),
          ],
        );
      },
    );
  }

  Widget _buildBentoSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required int delay,
    required VoidCallback onTap,
  }) {
    return _BentoSquareCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    ).animate(delay: delay.ms).fade().slideY(begin: 0.1);
  }

  Widget _buildBentoWideCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required int delay,
    bool isDestructive = false,
    required VoidCallback onTap,
  }) {
    return _BentoWideCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      isDestructive: isDestructive,
      onTap: onTap,
    ).animate(delay: delay.ms).fade().slideY(begin: 0.1);
  }

  void _showLogoutConfirmation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final colors = ctx.colors;
        final typo = ctx.typography;
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.bentoBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.bentoBorder, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.errorPrimary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      PhosphorIconsRegular.signOut,
                      color: colors.errorPrimary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Sair da conta?', style: typo.h2.copyWith(fontSize: 18)),
                  const SizedBox(height: 8),
                  Text(
                    'Você precisará entrar novamente para acessar suas conversas e dados.',
                    textAlign: TextAlign.center,
                    style: typo.body.copyWith(
                      fontSize: 14,
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.of(ctx).pop(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Cancelar',
                                style: typo.h2.copyWith(
                                  fontSize: 14,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            Navigator.of(ctx).pop();
                            await AuthService().signOut();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: colors.errorPrimary.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: colors.errorPrimary.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'Sair',
                                style: typo.h2.copyWith(
                                  fontSize: 14,
                                  color: colors.errorPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileHeaderCard extends StatefulWidget {
  final UserModel userModel;
  final bool isGuest;

  const _ProfileHeaderCard({required this.userModel, required this.isGuest});

  @override
  State<_ProfileHeaderCard> createState() => _ProfileHeaderCardState();
}

class _ProfileHeaderCardState extends State<_ProfileHeaderCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final name = widget.isGuest ? 'Visitante' : widget.userModel.displayName;
    final email = widget.isGuest ? '' : (widget.userModel.email ?? '');
    final initials = _getInitials(name);
    final accent = context.colors.accentPrimary;
    final secondary = context.colors.accentSecondary;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        HapticHelper.lightImpact();
        if (widget.isGuest) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
        } else {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (_) => const EditProfileScreen(),
          );
        }
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: widget.isGuest
                ? context.colors.bentoBackground.withValues(alpha: 0.75)
                : context.colors.bentoBackground.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: widget.isGuest
                  ? accent.withValues(alpha: 0.25)
                  : context.colors.bentoBorder,
              width: 1,
            ),
            boxShadow: widget.isGuest
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.08),
                      blurRadius: 24,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: widget.isGuest
                  ? _buildGuestContent(context, accent, secondary)
                  : _buildLoggedContent(context, name, email, initials),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoggedContent(
    BuildContext context,
    String name,
    String email,
    String initials,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.colors.accentPrimary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            initials,
            style: context.typography.h2.copyWith(
              fontSize: 16,
              color: context.colors.accentPrimary,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: context.typography.h2.copyWith(fontSize: 16),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: context.typography.body.copyWith(
                  fontSize: 13,
                  color: context.colors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Icon(
          PhosphorIconsRegular.caretRight,
          color: context.colors.textSecondary.withValues(alpha: 0.3),
          size: 20,
        ),
      ],
    );
  }

  Widget _buildGuestContent(
    BuildContext context,
    Color accent,
    Color secondary,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accent.withValues(alpha: 0.15),
                    secondary.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                PhosphorIconsRegular.userCirclePlus,
                color: accent,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Você está como visitante',
                    style: context.typography.h2.copyWith(fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Salve suas conversas, sincronize entre dispositivos e ganhe 5 créditos diários.',
                    style: context.typography.body.copyWith(
                      fontSize: 13,
                      color: context.colors.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                accent.withValues(alpha: 0.2),
                secondary.withValues(alpha: 0.15),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(PhosphorIconsRegular.signIn, color: accent, size: 18),
              const SizedBox(width: 8),
              Text(
                'Criar conta ou entrar',
                style: context.typography.h2.copyWith(
                  fontSize: 14,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

class _PlanBentoCard extends StatefulWidget {
  final bool isGuest;
  final String tier;
  final int creditsRemaining;

  const _PlanBentoCard({
    required this.isGuest,
    required this.tier,
    required this.creditsRemaining,
  });

  @override
  State<_PlanBentoCard> createState() => _PlanBentoCardState();
}

class _PlanBentoCardState extends State<_PlanBentoCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isPremium = widget.tier == 'premium';
    final isFreemium = !widget.isGuest && !isPremium;

    String planLabel;
    String planSubtitle;
    IconData planIcon;
    Color accentColor;

    if (widget.isGuest) {
      planLabel = 'Visitante';
      planSubtitle = 'Crie uma conta para desbloquear créditos diários.';
      planIcon = PhosphorIconsRegular.userCirclePlus;
      accentColor = context.colors.textSecondary;
    } else if (isPremium) {
      planLabel = 'Aether Premium';
      planSubtitle = 'Acesso ilimitado ativado. Explore sem barreiras.';
      planIcon = PhosphorIconsRegular.crown;
      accentColor = context.colors.accentPrimary;
    } else {
      planLabel = 'Plano Despertar';
      planSubtitle = '${widget.creditsRemaining} créditos restantes hoje.';
      planIcon = PhosphorIconsRegular.lightning;
      accentColor = context.colors.accentPrimary;
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        HapticHelper.lightImpact();
        if (widget.isGuest) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
        } else {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (_) => SubscriptionModal(currentPlan: widget.tier),
          );
        }
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: context.colors.bentoBackground.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.colors.bentoBorder, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: isPremium
                        ? AetherSparkleIcon(color: accentColor, size: 24)
                        : Icon(planIcon, color: accentColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          planLabel,
                          style: context.typography.h2.copyWith(
                            fontSize: 15,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          planSubtitle,
                          style: context.typography.caption.copyWith(
                            fontSize: 12,
                            color: context.colors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (isFreemium) ...[
                          const SizedBox(height: 10),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value:
                                  widget.creditsRemaining /
                                  FreemiumService.maxFreeMessages,
                              minHeight: 4,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.06,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                context.colors.accentPrimary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    PhosphorIconsRegular.caretRight,
                    color: context.colors.textSecondary.withValues(alpha: 0.3),
                    size: 20,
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

class _BentoSquareCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _BentoSquareCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_BentoSquareCard> createState() => _BentoSquareCardState();
}

class _BentoSquareCardState extends State<_BentoSquareCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        HapticHelper.lightImpact();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: context.colors.bentoBackground.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.colors.bentoBorder, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.icon,
                    color: context.colors.accentPrimary,
                    size: 28,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.title,
                    style: context.typography.h2.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: context.typography.caption.copyWith(
                      fontSize: 12,
                      color: context.colors.textSecondary,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

class _BentoWideCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDestructive;
  final VoidCallback onTap;

  const _BentoWideCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  State<_BentoWideCard> createState() => _BentoWideCardState();
}

class _BentoWideCardState extends State<_BentoWideCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final iconColor = widget.isDestructive
        ? context.colors.errorPrimary
        : context.colors.accentPrimary;
    final textColor = widget.isDestructive
        ? context.colors.errorPrimary
        : context.colors.textPrimary;
    final bgColor = widget.isDestructive
        ? context.colors.errorPrimary.withValues(alpha: 0.05)
        : context.colors.bentoBackground.withValues(alpha: 0.6);
    final borderColor = widget.isDestructive
        ? context.colors.errorPrimary.withValues(alpha: 0.1)
        : context.colors.bentoBorder;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        if (widget.isDestructive) {
          HapticHelper.lightImpact();
        } else {
          HapticHelper.lightImpact();
        }
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(widget.icon, color: iconColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: context.typography.h2.copyWith(
                            fontSize: 16,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: context.typography.body.copyWith(
                            fontSize: 13,
                            color: context.colors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    PhosphorIconsRegular.caretRight,
                    color: context.colors.textSecondary.withValues(alpha: 0.3),
                    size: 20,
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
