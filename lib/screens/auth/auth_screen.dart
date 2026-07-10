import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/widgets/ethereal_button.dart';
import 'package:flutter/gestures.dart';
import 'package:aether/screens/settings/settings_modals.dart';
import 'package:aether/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:aether/widgets/aether_sparkle_icon.dart';

class AuthScreen extends StatefulWidget {
  final bool isLogin;

  const AuthScreen({super.key, this.isLogin = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _isLogin;
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _acceptedTerms = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late TapGestureRecognizer _termsRecognizer;
  late TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.isLogin;
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => showTermsSheet(context);
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => showTermsSheet(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
    });
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
    });

    if (!_isLogin && !_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Você precisa aceitar os termos de uso para criar uma conta.",
            style: context.typography.body.copyWith(
              color: context.colors.background,
            ),
          ),
          backgroundColor: context.colors.accentSecondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    bool hasError = false;

    if (!_isLogin && name.isEmpty) {
      _nameError = "Por favor, insira seu nome.";
      hasError = true;
    }

    if (email.isEmpty) {
      _emailError = "Por favor, insira seu e-mail.";
      hasError = true;
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _emailError = "Insira um e-mail válido.";
      hasError = true;
    }

    if (password.isEmpty) {
      _passwordError = "Por favor, insira sua senha.";
      hasError = true;
    } else if (password.length < 6) {
      _passwordError = "A senha deve ter no mínimo 6 caracteres.";
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();

      if (_isLogin) {
        await authService.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await authService.signUpWithEmailAndPassword(
          name: name,
          email: email,
          password: password,
        );
      }

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        switch (e.code) {
          case 'user-not-found':
          case 'invalid-credential':
            _emailError =
                'Credenciais inválidas. Verifique os dados inseridos.';
            _passwordError = 'Credenciais inválidas.';
            break;
          case 'wrong-password':
            _passwordError = 'Senha incorreta.';
            break;
          case 'email-already-in-use':
            _emailError = 'Este e-mail já está em uso.';
            break;
          case 'invalid-email':
            _emailError = 'E-mail inválido.';
            break;
          case 'weak-password':
            _passwordError = 'A senha fornecida é muito fraca.';
            break;
          default:
            _emailError = 'Ocorreu um erro na autenticação.';
        }
      });
      return;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Falha na autenticação: ${e.toString()}",
            style: context.typography.body.copyWith(
              color: context.colors.background,
            ),
          ),
          backgroundColor: context.colors.accentSecondary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerText = _isLogin ? "Bem-vindo de volta" : "Sua Jornada Começa";
    final subHeaderText = _isLogin
        ? "Conecte-se para continuar sua ascensão."
        : "Sintonize sua frequência e crie sua conta.";
    final toggleText = _isLogin
        ? "Não possui um acesso? Criar Perfil"
        : "Já tem um acesso? Fazer Login";

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(PhosphorIconsRegular.caretLeft, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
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
                duration: 4000.ms,
                begin: const Offset(0.9, 0.9),
                end: const Offset(1.1, 1.1),
                curve: Curves.easeInOutSine,
              ),

          Positioned(
                bottom: -50,
                left: -50,
                child: Container(
                  width: 250,
                  height: 250,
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
                duration: 5000.ms,
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.2, 1.2),
                curve: Curves.easeInOutSine,
              ),

          SafeArea(
            top: false,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 32.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child:
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.colors.bentoBackground,
                              border: Border.all(
                                color: context.colors.bentoBorder,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: context.colors.accentPrimary
                                      .withValues(alpha: 0.2),
                                  blurRadius: 32,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: AetherSparkleIcon(
                              size: 48,
                              color: context.colors.accentPrimary,
                            ),
                          ).animate().scale(
                            duration: 600.ms,
                            curve: Curves.easeOutBack,
                          ),
                    ),
                    const SizedBox(height: 32),

                    Text(
                      headerText,
                      textAlign: TextAlign.center,
                      style: context.typography.h1.copyWith(fontSize: 28),
                    ).animate().fade(duration: 500.ms).slideY(begin: 0.2),
                    const SizedBox(height: 12),
                    Text(
                          subHeaderText,
                          textAlign: TextAlign.center,
                          style: context.typography.body.copyWith(
                            color: context.colors.textSecondary,
                            fontSize: 16,
                          ),
                        )
                        .animate(delay: 100.ms)
                        .fade(duration: 500.ms)
                        .slideY(begin: 0.2),
                    const SizedBox(height: 48),

                    Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: context.colors.bentoBackground.withValues(
                              alpha: 0.72,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: context.colors.bentoBorder,
                            ),
                          ),
                          child: AutofillGroup(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (!_isLogin) ...[
                                  _buildTextField(
                                        label: "Nome",
                                        icon: PhosphorIconsLight.user,
                                        hint: "Como devemos chamá-lo?",
                                        controller: _nameController,
                                        textInputAction: TextInputAction.next,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        autofillHints: const [
                                          AutofillHints.name,
                                        ],
                                        keyboardType: TextInputType.name,
                                        errorText: _nameError,
                                      )
                                      .animate(delay: 200.ms)
                                      .fade()
                                      .slideX(begin: -0.1),
                                  const SizedBox(height: 16),
                                ],
                                _buildTextField(
                                      label: "Email",
                                      icon: PhosphorIconsLight.envelopeSimple,
                                      hint: "seu@email.com",
                                      keyboardType: TextInputType.emailAddress,
                                      controller: _emailController,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.email,
                                      ],
                                      autocorrect: false,
                                      errorText: _emailError,
                                    )
                                    .animate(delay: 300.ms)
                                    .fade()
                                    .slideX(begin: -0.1),
                                const SizedBox(height: 16),
                                _buildTextField(
                                      label: "Senha",
                                      icon: PhosphorIconsLight.lockKey,
                                      hint: "••••••••",
                                      isPassword: true,
                                      controller: _passwordController,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      onSubmitted: (_) => _submit(),
                                      errorText: _passwordError,
                                    )
                                    .animate(delay: 400.ms)
                                    .fade()
                                    .slideX(begin: -0.1),

                                if (_isLogin) ...[
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {},
                                      style: TextButton.styleFrom(
                                        foregroundColor:
                                            context.colors.accentSecondary,
                                        padding: EdgeInsets.zero,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        "Esqueceu a senha?",
                                        style: context.typography.body.copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ).animate(delay: 500.ms).fade(),
                                ],
                              ],
                            ),
                          ),
                        )
                        .animate(delay: 200.ms)
                        .fade(duration: 600.ms)
                        .slideY(begin: 0.2),

                    if (!_isLogin) ...[
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _acceptedTerms,
                              onChanged: (val) {
                                setState(() {
                                  _acceptedTerms = val ?? false;
                                });
                              },
                              activeColor: context.colors.accentPrimary,
                              checkColor: context.colors.background,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: "Eu aceito os ",
                                style: context.typography.body.copyWith(
                                  color: context.colors.textSecondary,
                                  fontSize: 13,
                                ),
                                children: [
                                  TextSpan(
                                    text: "Termos de Uso",
                                    style: TextStyle(
                                      color: context.colors.accentPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    recognizer: _termsRecognizer,
                                  ),
                                  const TextSpan(text: " e a "),
                                  TextSpan(
                                    text: "Política de Privacidade",
                                    style: TextStyle(
                                      color: context.colors.accentPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    recognizer: _privacyRecognizer,
                                  ),
                                  const TextSpan(text: "."),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ).animate(delay: 500.ms).fade(),
                    ],

                    const SizedBox(height: 32),

                    EtherealButton(
                          onTap: _submit,
                          text: _isLogin
                              ? 'Acessar Plataforma'
                              : 'Criar minha Conta',
                          isLoading: _isLoading,
                          variant: (!_isLogin && !_acceptedTerms)
                              ? EtherealButtonVariant.secondary
                              : EtherealButtonVariant.primary,
                        )
                        .animate(delay: 600.ms)
                        .fade()
                        .scale(begin: const Offset(0.9, 0.9)),

                    const SizedBox(height: 24),

                    TextButton(
                      onPressed: _toggleMode,
                      style: TextButton.styleFrom(
                        foregroundColor: context.colors.textSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        toggleText,
                        style: context.typography.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ).animate(delay: 700.ms).fade(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    required String hint,
    bool isPassword = false,
    TextInputType? keyboardType,
    TextEditingController? controller,
    TextInputAction? textInputAction,
    Iterable<String>? autofillHints,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool autocorrect = true,
    void Function(String)? onSubmitted,
    String? errorText,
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
          obscureText: isPassword ? _obscurePassword : false,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          textCapitalization: textCapitalization,
          autocorrect: autocorrect,
          onSubmitted: onSubmitted,
          style: context.typography.body.copyWith(
            color: context.colors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: context.typography.body.copyWith(
              color: context.colors.textSecondary.withValues(alpha: 0.5),
            ),
            errorText: errorText,
            errorStyle: context.typography.caption.copyWith(
              color: context.colors.accentSecondary,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: context.colors.accentSecondary.withValues(alpha: 0.5),
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.colors.accentSecondary),
            ),
            prefixIcon: Icon(
              icon,
              color: context.colors.textSecondary,
              size: 20,
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? PhosphorIconsLight.eye
                          : PhosphorIconsLight.eyeSlash,
                      color: context.colors.textSecondary,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.03),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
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
