import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/widgets/ethereal_button.dart';
import 'package:aether/screens/settings/settings_modals.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isInit = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          setState(() {
            _nameController.text = data['name'] ?? user.displayName ?? '';
            _emailController.text = data['email'] ?? user.email ?? '';
            _isInit = true;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "O nome não pode ser vazio.",
            style: context.typography.body.copyWith(
              color: context.colors.background,
            ),
          ),
          backgroundColor: context.colors.accentSecondary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await user.updateDisplayName(name);

      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {'name': name, 'updatedAt': FieldValue.serverTimestamp()},
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Dados atualizados com sucesso.",
            style: context.typography.body.copyWith(
              color: context.colors.background,
            ),
          ),
          backgroundColor: context.colors.accentPrimary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Erro ao atualizar dados: \$e",
            style: context.typography.body.copyWith(
              color: context.colors.background,
            ),
          ),
          backgroundColor: context.colors.accentSecondary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          Positioned(
                top: -100,
                right: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        context.colors.accentPrimary.withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                      stops: const [0.1, 1.0],
                    ),
                  ),
                ),
              )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                duration: 4000.ms,
                begin: const Offset(0.9, 0.9),
                end: const Offset(1.1, 1.1),
                curve: Curves.easeInOutSine,
              ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 24, 20, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          PhosphorIconsRegular.caretLeft,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Text(
                          "Editar Dados",
                          textAlign: TextAlign.center,
                          style: context.typography.h2,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: !_isInit
                      ? Center(
                          child: CircularProgressIndicator(
                            color: context.colors.accentPrimary,
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: context.colors.bentoBackground
                                      .withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: context.colors.bentoBorder,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Informações Pessoais",
                                      style: context.typography.h2,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Ajuste como a Nyx se referirá a você.",
                                      style: context.typography.body.copyWith(
                                        color: context.colors.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    _buildTextField(
                                      label: "Nome",
                                      icon: PhosphorIconsLight.user,
                                      controller: _nameController,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildTextField(
                                      label: "Email",
                                      icon: PhosphorIconsLight.envelopeSimple,
                                      controller: _emailController,
                                      enabled: false,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "O email não pode ser editado no momento.",
                                      style: context.typography.caption
                                          .copyWith(
                                            color: context.colors.textSecondary
                                                .withValues(alpha: 0.5),
                                          ),
                                    ),
                                  ],
                                ),
                              ).animate().fade().slideY(begin: 0.1),
                              const SizedBox(height: 32),
                              EtherealButton(
                                    onTap: _saveProfile,
                                    text: "Salvar Alterações",
                                    isLoading: _isLoading,
                                  )
                                  .animate(delay: 100.ms)
                                  .fade()
                                  .slideY(begin: 0.1),
                              const SizedBox(height: 16),
                              Center(
                                child:
                                    TextButton(
                                          onPressed: () =>
                                              showDeleteAccountSheet(context),
                                          child: Text(
                                            "Excluir Conta Permanente",
                                            style: context.typography.body
                                                .copyWith(
                                                  color: context
                                                      .colors
                                                      .errorPrimary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        )
                                        .animate(delay: 150.ms)
                                        .fade()
                                        .slideY(begin: 0.1),
                              ),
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

  Widget _buildTextField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.typography.caption.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          style: context.typography.body.copyWith(
            color: enabled
                ? context.colors.textPrimary
                : context.colors.textSecondary.withValues(alpha: 0.5),
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: context.colors.textSecondary,
              size: 20,
            ),
            filled: true,
            fillColor: enabled
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.transparent,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.02),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: context.colors.accentPrimary.withValues(alpha: 0.5),
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }
}
