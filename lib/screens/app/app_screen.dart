import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:aether/screens/dashboard/dashboard_screen.dart';
import 'package:aether/screens/ai_tools/ai_tools_view.dart';
import 'package:aether/screens/history/history_view.dart';
import 'package:aether/screens/settings/settings_view.dart';
import 'package:aether/widgets/ethereal_navigation_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:aether/data/repositories/tracker_repository.dart';
import 'package:aether/services/notification_service.dart';

/// Shell global que gerencia a navegação entre as tabs e posiciona
/// o [EtherealNavigationBar] fixo na parte inferior.
///
/// Cada tab é mantida viva via [IndexedStack] para preservar estado.
class AppScreen extends StatefulWidget {
  const AppScreen({super.key});

  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _handleDailyCheckIn();
  }

  Future<void> _handleDailyCheckIn() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.isAnonymous) {
      try {
        await TrackerRepository().checkIn(user.uid);
        await NotificationService().init(user.uid);
      } catch (e) {
        debugPrint("Failed to execute background initializations: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  DashboardScreen(
                    key: const ValueKey('home'),
                    onHistoryTap: () => setState(() => _currentIndex = 2),
                  ),
                  const AiToolsView(key: ValueKey('ai_tools')),
                  const HistoryView(key: ValueKey('history')),
                  const SettingsView(key: ValueKey('settings')),
                ],
              ),
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child:
                  EtherealNavigationBar(
                        currentIndex: _currentIndex,
                        onTabSelected: (index) {
                          setState(() => _currentIndex = index);
                        },
                      )
                      .animate(delay: 600.ms)
                      .fade(duration: 800.ms)
                      .slideY(begin: 0.2, end: 0, curve: Curves.easeOutBack),
            ),
          ),
        ],
      ),
    );
  }
}
