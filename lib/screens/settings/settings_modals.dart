import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/data/providers/theme_provider.dart';
import 'package:aether/data/services/api_client.dart';
import 'package:aether/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:aether/widgets/ethereal_button.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:aether/widgets/aether_sparkle_icon.dart';

void _updateSetting(String uid, String key, dynamic value) {
  FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('settings')
      .doc('preferences')
      .set({key: value}, SetOptions(merge: true));
}

class _BaseSettingsSheet extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final List<Widget> children;

  const _BaseSettingsSheet({
    required this.title,
    required this.description,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.background.withValues(alpha: 0.85),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: SafeArea(
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Icon(icon, color: context.colors.accentPrimary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: context.typography.h1.copyWith(fontSize: 24),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        PhosphorIconsRegular.x,
                        color: Colors.white54,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: context.typography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),
                ...children,
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    ).animate().slideY(begin: 0.5, curve: Curves.easeOutCubic);
  }
}

void showThemeSheet(BuildContext context) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => ListenableBuilder(
      listenable: themeProvider,
      builder: (context, _) {
        final currentTheme = themeProvider.themeName;

        return Container(
          decoration: BoxDecoration(
            color: context.colors.background.withValues(alpha: 0.85),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
                width: 1,
              ),
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: SafeArea(
              bottom: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(
                          PhosphorIconsRegular.palette,
                          color: context.colors.accentPrimary,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Tema Visual",
                            style: context.typography.h1.copyWith(fontSize: 24),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            PhosphorIconsRegular.x,
                            color: Colors.white54,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Escolha a identidade visual do seu Aether.",
                      style: context.typography.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    LayoutGrid(
                      columnSizes: [1.fr, 1.fr, 1.fr],
                      rowSizes: [
                        62.px,
                        62.px,
                        62.px,
                        62.px,
                        62.px,
                        62.px,
                        62.px,
                        62.px,
                      ],
                      columnGap: 0,
                      rowGap: 0,
                      children: [
                        _buildThemeCard(
                          context,
                          user.uid,
                          'cyber_ethereal',
                          'Cyber Ethereal',
                          'assets/themes/theme_cyber_ethereal.svg',
                          AppThemeColors.cyberEthereal,
                          currentTheme == 'cyber_ethereal',
                          wide: true,
                        ).withGridPlacement(
                          columnStart: 0,
                          columnSpan: 2,
                          rowStart: 0,
                          rowSpan: 2,
                        ),

                        _buildThemeCard(
                          context,
                          user.uid,
                          'void',
                          'Void',
                          'assets/themes/theme_void.svg',
                          AppThemeColors.voidTheme,
                          currentTheme == 'void',
                        ).withGridPlacement(
                          columnStart: 2,
                          columnSpan: 1,
                          rowStart: 0,
                          rowSpan: 2,
                        ),

                        _buildThemeCard(
                          context,
                          user.uid,
                          'nova',
                          'Nova',
                          'assets/themes/theme_nova.svg',
                          AppThemeColors.nova,
                          currentTheme == 'nova',
                        ).withGridPlacement(
                          columnStart: 0,
                          columnSpan: 1,
                          rowStart: 2,
                          rowSpan: 2,
                        ),

                        _buildThemeCard(
                          context,
                          user.uid,
                          'nebula',
                          'Nebula',
                          'assets/themes/theme_nebula.svg',
                          AppThemeColors.nebula,
                          currentTheme == 'nebula',
                          wide: true,
                        ).withGridPlacement(
                          columnStart: 1,
                          columnSpan: 2,
                          rowStart: 2,
                          rowSpan: 2,
                        ),

                        _buildThemeCard(
                          context,
                          user.uid,
                          'aurora',
                          'Aurora',
                          'assets/themes/theme_aurora.svg',
                          AppThemeColors.aurora,
                          currentTheme == 'aurora',
                          wide: true,
                        ).withGridPlacement(
                          columnStart: 0,
                          columnSpan: 2,
                          rowStart: 4,
                          rowSpan: 2,
                        ),

                        _buildThemeCard(
                          context,
                          user.uid,
                          'eclipse',
                          'Eclipse',
                          'assets/themes/theme_eclipse.svg',
                          AppThemeColors.eclipse,
                          currentTheme == 'eclipse',
                        ).withGridPlacement(
                          columnStart: 2,
                          columnSpan: 1,
                          rowStart: 4,
                          rowSpan: 2,
                        ),

                        _buildThemeCard(
                          context,
                          user.uid,
                          'phantom',
                          'Phantom',
                          'assets/themes/theme_phantom.svg',
                          AppThemeColors.phantom,
                          currentTheme == 'phantom',
                        ).withGridPlacement(
                          columnStart: 0,
                          columnSpan: 1,
                          rowStart: 6,
                          rowSpan: 2,
                        ),

                        _buildThemeCard(
                          context,
                          user.uid,
                          'solstice',
                          'Solstice',
                          'assets/themes/theme_solstice.svg',
                          AppThemeColors.solstice,
                          currentTheme == 'solstice',
                          wide: true,
                        ).withGridPlacement(
                          columnStart: 1,
                          columnSpan: 2,
                          rowStart: 6,
                          rowSpan: 2,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ).animate().slideY(begin: 0.5, curve: Curves.easeOutCubic);
      },
    ),
  );
}

Widget _buildThemeCard(
  BuildContext context,
  String uid,
  String themeKey,
  String themeName,
  String svgPath,
  AppThemeColors themeColors,
  bool isSelected, {
  bool wide = false,
}) {
  return GestureDetector(
    onTap: () {
      _updateSetting(uid, 'theme', themeKey);
      themeProvider.setTheme(themeKey);
    },
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: themeColors.bentoBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected
              ? themeColors.accentPrimary.withValues(alpha: 0.7)
              : themeColors.bentoBorder,
          width: isSelected ? 1.8 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: themeColors.accentPrimary.withValues(alpha: 0.15),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: wide ? 16 : 10, vertical: 10),
        child: wide
            ? Row(
                children: [
                  SvgPicture.asset(svgPath, width: 48, height: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                themeName,
                                style: TextStyle(
                                  color: themeColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                PhosphorIconsFill.checkCircle,
                                color: themeColors.accentPrimary,
                                size: 18,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildColorStrip(themeColors),
                      ],
                    ),
                  ),
                ],
              )
            : Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(svgPath, width: 36, height: 36),
                        const SizedBox(height: 6),
                        Text(
                          themeName,
                          style: TextStyle(
                            color: themeColors.textPrimary,
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        _buildColorStrip(themeColors),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Icon(
                        PhosphorIconsFill.checkCircle,
                        color: themeColors.accentPrimary,
                        size: 15,
                      ),
                    ),
                ],
              ),
      ),
    ),
  );
}

Widget _buildColorStrip(AppThemeColors themeColors) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _colorDot(themeColors.background, border: themeColors.bentoBorder),
      const SizedBox(width: 4),
      _colorDot(themeColors.accentPrimary),
      const SizedBox(width: 4),
      _colorDot(themeColors.accentSecondary),
      const SizedBox(width: 4),
      _colorDot(themeColors.textPrimary),
    ],
  );
}

Widget _colorDot(Color color, {Color? border}) {
  return Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: border != null ? Border.all(color: border, width: 0.8) : null,
    ),
  );
}

void showNotificationsSheet(BuildContext context) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('preferences')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final settings = snapshot.data!.data() as Map<String, dynamic>? ?? {};

        return _BaseSettingsSheet(
          title: "Notificações",
          description: "O que o universo deve te lembrar?",
          icon: PhosphorIconsRegular.bellRinging,
          children: [
            _buildSwitchTile(
              context,
              "Lembretes de Reflexão",
              "Avisos diários para sincronizar",
              settings['notifications_reflection'] ?? true,
              (v) => _updateSetting(user.uid, 'notifications_reflection', v),
            ),
            _buildSwitchTile(
              context,
              "Dicas Cósmicas",
              "Atualizações sobre seu progresso e Insights da IA",
              settings['notifications_cosmic_tips'] ?? true,
              (v) => _updateSetting(user.uid, 'notifications_cosmic_tips', v),
            ),
            _buildSwitchTile(
              context,
              "Novidades",
              "Recursos e novos módulos",
              false,
              null,
            ),
          ],
        );
      },
    ),
  );
}

void showPrivacySheet(BuildContext context) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('preferences')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final settings = snapshot.data!.data() as Map<String, dynamic>? ?? {};

        return _BaseSettingsSheet(
          title: "Privacidade",
          description: "Sua mente está segura.",
          icon: PhosphorIconsRegular.shieldCheck,
          children: [
            _buildSwitchTile(
              context,
              "IA Anônima",
              "Permitir que a IA aprenda anonimamente",
              settings['privacy_anonymous_ai'] ?? false,
              (v) => _updateSetting(user.uid, 'privacy_anonymous_ai', v),
            ),
            _buildSwitchTile(
              context,
              "Sincronização em Nuvem",
              user.isAnonymous
                  ? "Requer um perfil criado para salvar."
                  : "Fazer backup criptografado",
              settings['privacy_cloud_sync'] ?? true,
              user.isAnonymous
                  ? null
                  : (v) => _updateSetting(user.uid, 'privacy_cloud_sync', v),
              disabled: user.isAnonymous,
            ),
            const SizedBox(height: 16),
            EtherealButton(
              onTap: () {},
              text: "Baixar meus dados",
              variant: EtherealButtonVariant.secondary,
            ),
          ],
        );
      },
    ),
  );
}

void showTermsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _BaseSettingsSheet(
      title: "Termos e Privacidade",
      description: "Como a Nyx guia, protege e aprende com você.",
      icon: PhosphorIconsRegular.fileText,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colors.bentoBackground.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Transparência Akáshica",
                style: context.typography.body.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colors.accentPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "1. Coleta e Análise: Ao utilizar o Aether, seus dados, interações e reflexões são ativamente coletados e analisados pelo nosso motor de IA.\n\n2. Reuso e Melhoria: Usamos os padrões celestiais de todos os exploradores para treinar, melhorar e adaptar nossos algoritmos e respostas continuamente.\n\n3. Propriedade: Suas memórias são suas, mas a luz que elas geram ajuda a iluminar o caminho de todos. Nunca venderemos seus dados pessoais de forma direta a terceiros.\n\n4. Responsabilidade: O Aether é um farol interno e não substitui aconselhamento médico ou psicológico profissional.",
                style: context.typography.body.copyWith(
                  fontSize: 14,
                  height: 1.6,
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void showAboutSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _BaseSettingsSheet(
      title: "Sobre o Aether",
      description: "Mapeando o cosmos interior.",
      icon: PhosphorIconsRegular.info,
      children: [
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.bentoBackground,
                  border: Border.all(color: context.colors.bentoBorder),
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.accentPrimary.withValues(
                        alpha: 0.2,
                      ),
                      blurRadius: 32,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: AetherSparkleIcon(
                  color: context.colors.accentPrimary,
                  size: 48,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Aether",
                style: context.typography.h1.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 8),
              Text(
                "Versão 1.0.0 Alpha",
                style: context.typography.caption.copyWith(
                  color: context.colors.accentSecondary,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Criado a partir da poeira estelar para ajudar mentes a se conectarem com sua própria frequência. O Aether utiliza IA avançada em um ambiente Cyber-Minimalista para proporcionar reflexão, expansão e registros precisos da sua evolução pessoal.",
                textAlign: TextAlign.center,
                style: context.typography.body.copyWith(
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    PhosphorIconsRegular.code,
                    color: context.colors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text("Forged in Flutter", style: context.typography.caption),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void showHelpSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _BaseSettingsSheet(
      title: "Ajuda e Suporte",
      description: "Estamos aqui para guiar seu caminho.",
      icon: PhosphorIconsRegular.lifebuoy,
      children: [
        EtherealButton(
          onTap: () {},
          text: "Falar com o Suporte (Email)",
          variant: EtherealButtonVariant.secondary,
        ),
        const SizedBox(height: 16),
        EtherealButton(
          onTap: () {},
          text: "Acessar FAQ Cósmico",
          variant: EtherealButtonVariant.outline,
        ),
      ],
    ),
  );
}

void showDeleteAccountSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _DeleteAccountSheet(),
  );
}

class _DeleteAccountSheet extends StatefulWidget {
  const _DeleteAccountSheet();

  @override
  State<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<_DeleteAccountSheet> {
  bool _isDeleting = false;

  Future<void> _deleteAccount() async {
    if (_isDeleting) return;
    setState(() => _isDeleting = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      // The API erases Qdrant memories, the Firestore tree and the Auth
      // account. Only on success do we tear down the local session.
      await ApiClient().delete('/user/account');
      await AuthService().signOut();

      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Conta excluída. Seus dados foram apagados.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e is TimeoutApiException
                ? 'A exclusão demorou demais. Tente novamente.'
                : 'Não foi possível excluir a conta. Nada foi apagado.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _BaseSettingsSheet(
      title: "Excluir Conta",
      description:
          "Ação irreversível. Isso apagará todos os seus astros, reflexões e registros akáshicos para sempre.",
      icon: PhosphorIconsRegular.warningCircle,
      children: [
        EtherealButton(
          onTap: _isDeleting ? () {} : _deleteAccount,
          text: _isDeleting ? "Desintegrando..." : "Sim, Desintegrar Conta",
          variant: EtherealButtonVariant.danger,
        ),
      ],
    );
  }
}

Widget _buildSwitchTile(
  BuildContext context,
  String title,
  String subtitle,
  bool value,
  Function(bool)? onChanged, {
  bool disabled = false,
}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.typography.body.copyWith(
                  fontWeight: FontWeight.bold,
                  color: disabled
                      ? context.colors.textSecondary.withValues(alpha: 0.5)
                      : context.colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: context.typography.caption.copyWith(
                  color: context.colors.textSecondary.withValues(
                    alpha: disabled ? 0.3 : 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: context.colors.background,
          activeTrackColor: context.colors.accentPrimary,
          inactiveThumbColor: context.colors.textSecondary,
          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
        ),
      ],
    ),
  );
}
