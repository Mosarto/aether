import 'package:aether/screens/chat/widgets/paywall_modal.dart';
import 'package:aether/screens/settings/subscription_modal.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

ThemeData _testTheme() {
  const colors = AppThemeColors.cyberEthereal;
  final typography = AppThemeTypography.fromColors(colors);

  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: colors.background,
    colorScheme: ColorScheme.dark(
      primary: colors.accentPrimary,
      secondary: colors.accentSecondary,
      surface: colors.bentoBackground,
      error: colors.errorPrimary,
      onPrimary: colors.background,
      onSecondary: colors.background,
      onSurface: colors.textPrimary,
      onError: Colors.white,
    ),
    extensions: <ThemeExtension<dynamic>>[colors, typography],
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(theme: _testTheme(), home: child);
}

void main() {
  setUp(() {
    // Disable flutter_animate animations in tests to avoid pending timers
    Animate.restartOnHotReload = false;
  });

  group('Paywall flow', () {
    testWidgets('PaywallModal renders title and subtitle', (tester) async {
      await tester.pumpWidget(_wrap(const PaywallModal()));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Sua Jornada Aguarda'), findsOneWidget);
      expect(find.textContaining('Nyx tem muito mais'), findsOneWidget);
    });

    testWidgets('PaywallModal renders benefit chips', (tester) async {
      await tester.pumpWidget(_wrap(const PaywallModal()));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Reflexões Ilimitadas'), findsOneWidget);
      expect(find.text('Memória Expandida'), findsOneWidget);
      expect(find.text('Insights Profundos'), findsOneWidget);
    });

    testWidgets('PaywallModal renders CTA and back buttons', (tester) async {
      await tester.pumpWidget(_wrap(const PaywallModal()));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Explorar Planos'), findsOneWidget);
      expect(find.text('Voltar'), findsOneWidget);
    });

    testWidgets('Voltar pops the paywall route', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _testTheme(),
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PaywallModal(),
                        ),
                      );
                    },
                    child: const Text('Abrir paywall'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.pump();
      await tester.tap(find.text('Abrir paywall'));
      // Pump multiple frames to complete route transition + animations
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Sua Jornada Aguarda'), findsOneWidget);

      await tester.tap(find.text('Voltar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Sua Jornada Aguarda'), findsNothing);
      expect(find.text('Abrir paywall'), findsOneWidget);
    });

    testWidgets('Explorar Planos opens SubscriptionModal', (tester) async {
      await tester.pumpWidget(_wrap(const PaywallModal()));
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('Explorar Planos'));
      // Pump multiple frames to complete route transition
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Evolua sua Jornada'), findsOneWidget);
    });

    testWidgets('SubscriptionModal highlights Fase Astral', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SubscriptionModal(
            currentPlan: 'despertar',
            highlightPlan: 'astral',
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Evolua sua Jornada'), findsOneWidget);
      expect(find.text('Recomendado'), findsOneWidget);
    });
  });
}
