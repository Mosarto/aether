import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:aether/data/models/akashic_record.dart';
import 'package:aether/data/repositories/summary_repository.dart';
import 'package:aether/screens/dashboard/widgets/header_section.dart';
import 'package:aether/widgets/orb_section.dart';
import 'package:aether/screens/dashboard/widgets/constellation_card.dart';
import 'package:aether/screens/dashboard/widgets/ai_sync_card.dart';
import 'package:aether/screens/dashboard/widgets/akashic_archive_list.dart';
import 'package:aether/screens/akashic_detail/akashic_detail_screen.dart';
import 'package:aether/screens/chat/reflection_chat_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/data/models/user_model.dart';
import 'package:aether/data/models/user_tracker.dart';
import 'package:aether/data/repositories/tracker_repository.dart';

List<double> _calculateWeeklyClarity(List<DateTime> checkIns) {
  final now = DateTime.now();
  final list = List<double>.filled(7, 0.0);
  for (int i = 0; i < 7; i++) {
    final t = now.subtract(Duration(days: 6 - i));
    final hasCheck = checkIns.any(
      (d) => d.year == t.year && d.month == t.month && d.day == t.day,
    );
    list[i] = hasCheck ? 1.0 : 0.1;
  }
  return list;
}

/// Tela Home (tab 0) — Orbe, Constelação, Akáshico.
///
/// Não gerencia mais a navegação; isso é responsabilidade do [AppScreen].
class DashboardScreen extends StatelessWidget {
  final VoidCallback? onHistoryTap;

  const DashboardScreen({super.key, this.onHistoryTap});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Erro ao carregar dados: ${snapshot.error}',
              style: TextStyle(color: context.colors.errorPrimary),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(
            child: Text(
              'Perfil não encontrado.',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        final userModel = UserModel.fromFirestore(snapshot.data!);

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            const SliverGap(24),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                        HeaderSection(userName: userModel.displayName),
                        const SizedBox(height: 32),

                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.48,
                          child: OrbSection(
                            onTapInput: (rotationValue) {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => ReflectionChatScreen(
                                        initialRotation: rotationValue,
                                      ),
                                  transitionsBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                        child,
                                      ) {
                                        return FadeTransition(
                                          opacity: CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeInOut,
                                          ),
                                          child: child,
                                        );
                                      },
                                  transitionDuration: const Duration(
                                    milliseconds: 800,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),

                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.22,
                          child: Row(
                            children: [
                              Expanded(
                                child: FutureBuilder<UserTracker>(
                                  future: TrackerRepository().getTracker(
                                    user.uid,
                                  ),
                                  builder: (context, snapshot) {
                                    final clarity = snapshot.hasData
                                        ? _calculateWeeklyClarity(
                                            snapshot.data!.checkInDates,
                                          )
                                        : [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
                                    return ConstellationCard(
                                      weeklyClarity: clarity,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: AISyncCard(
                                  syncMessage: userModel.dailyVerse,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ]
                      .animate(interval: 100.ms)
                      .fade(duration: 800.ms)
                      .slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: StreamBuilder<List<AkashicRecord>>(
                stream: SummaryRepository().streamSummaries(
                  user.uid,
                  limit: 10,
                ),
                builder: (context, summarySnapshot) {
                  List<AkashicRecord> records = [];

                  if (summarySnapshot.hasData) {
                    records = summarySnapshot.data!;
                  }

                  return SizedBox(
                        height: MediaQuery.of(context).size.height * 0.24,
                        child: AkashicArchiveList(
                          records: records,
                          onViewAll: onHistoryTap,
                          onRecordTap: (record) {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                pageBuilder: (context, animation, secondaryAnimation) =>
                                    AkashicDetailScreen(record: record),
                                transitionsBuilder: (context, a, secondaryAnimation, child) =>
                                    FadeTransition(opacity: a, child: child),
                              ),
                            );
                          },
                        ),
                      )
                      .animate(delay: 500.ms)
                      .fade(duration: 800.ms)
                      .slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad);
                },
              ),
            ),

            const SliverGap(120),
          ],
        );
      },
    );
  }
}
