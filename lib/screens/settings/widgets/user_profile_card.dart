import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/data/models/api_models.dart';
import 'package:aether/data/services/api_client.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/widgets/bento_card.dart';

class UserProfileCard extends StatefulWidget {
  const UserProfileCard({super.key});

  @override
  State<UserProfileCard> createState() => _UserProfileCardState();
}

class _UserProfileCardState extends State<UserProfileCard> {
  ApiUserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await ApiClient().get('/user/profile');
      if (mounted) {
        setState(() {
          _profile = ApiUserProfile.fromMap(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: BentoCard(
        padding: const EdgeInsets.all(20),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isLoading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(),
                  ),
                )
              : (_profile == null || _isEmptyProfile(_profile!))
              ? _buildEmptyState(context)
              : _buildProfileContent(context, _profile!),
        ),
      ),
    ).animate(delay: 180.ms).fade().slideY(begin: 0.1);
  }

  bool _isEmptyProfile(ApiUserProfile profile) {
    return profile.personalitySummary.isEmpty &&
        profile.emotionalState.isEmpty &&
        profile.recurringThemes.isEmpty &&
        profile.spiritualProgress.isEmpty;
  }

  Widget _buildEmptyState(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 132),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              PhosphorIconsRegular.sparkle,
              color: context.colors.accentPrimary.withValues(alpha: 0.6),
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              "Perfil em formação...",
              textAlign: TextAlign.center,
              style: context.typography.body.copyWith(
                color: context.colors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, ApiUserProfile profile) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              PhosphorIconsRegular.sparkle,
              color: context.colors.accentPrimary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              "Sua Essência",
              style: context.typography.h2.copyWith(fontSize: 16),
            ),
          ],
        ),
        if (profile.personalitySummary.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            profile.personalitySummary,
            style: context.typography.body.copyWith(
              fontSize: 13,
              color: context.colors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
        if (profile.emotionalState.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                PhosphorIconsRegular.heartbeat,
                color: context.colors.accentSecondary,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  profile.emotionalState,
                  style: context.typography.body.copyWith(
                    fontSize: 13,
                    color: context.colors.accentSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (profile.recurringThemes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: profile.recurringThemes.map((theme) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: context.colors.accentPrimary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.colors.accentPrimary.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  theme.toUpperCase(),
                  style: context.typography.caption.copyWith(
                    fontSize: 11,
                    color: context.colors.accentPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        if (profile.spiritualProgress.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                PhosphorIconsRegular.path,
                color: context.colors.textSecondary,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  profile.spiritualProgress,
                  style: context.typography.body.copyWith(
                    fontSize: 13,
                    color: context.colors.textSecondary,
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
