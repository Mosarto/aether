import 'package:aether/data/models/akashic_record.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:aether/utils/haptic_helper.dart';
import 'package:aether/widgets/bento_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Cosmic detail view for an Akashic Record — the "Evolution Diary" entry.
///
/// Shows: aurora header, tool badge, mood chip + intensity bar,
/// key insight block, full snippet, and ethereal tag chips.
class AkashicDetailScreen extends StatelessWidget {
  final AkashicRecord record;

  const AkashicDetailScreen({super.key, required this.record});

  // ── Tool badge labels ──────────────────────────────────────────────
  static const _toolLabels = <String, String>{
    'session_summary': 'Conversa com Nyx',
    'dream': 'Sonhos',
    'aura': 'Leitura de Aura',
    'stoic': 'Estoicismo',
    'sync': 'Sincronicidade',
  };

  static const _toolIcons = <String, IconData>{
    'session_summary': PhosphorIconsRegular.chatCircleDots,
    'dream': PhosphorIconsRegular.moonStars,
    'aura': PhosphorIconsRegular.sparkle,
    'stoic': PhosphorIconsRegular.columns,
    'sync': PhosphorIconsRegular.infinity,
  };

  // ── Mood colors ────────────────────────────────────────────────────
  static Color _moodColor(String mood) {
    switch (mood) {
      case 'catártico':
        return Colors.amberAccent;
      case 'sereno':
        return Colors.lightBlueAccent;
      case 'esperançoso':
        return Colors.cyanAccent;
      case 'empoderado':
        return Colors.orangeAccent;
      case 'ansioso':
        return const Color(0xFFEF9A9A); // muted red
      case 'melancólico':
        return const Color(0xFFCE93D8); // muted purple
      default:
        return Colors.white70;
    }
  }

  static const _moodLabels = <String, String>{
    'sereno': 'Sereno',
    'ansioso': 'Ansioso',
    'esperançoso': 'Esperançoso',
    'catártico': 'Catártico',
    'melancólico': 'Melancólico',
    'empoderado': 'Empoderado',
  };

  static const _moodIcons = <String, IconData>{
    'sereno': PhosphorIconsRegular.drop,
    'ansioso': PhosphorIconsRegular.lightning,
    'esperançoso': PhosphorIconsRegular.sun,
    'catártico': PhosphorIconsRegular.fire,
    'melancólico': PhosphorIconsRegular.cloud,
    'empoderado': PhosphorIconsRegular.shield,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typo = context.typography;

    return Scaffold(
      backgroundColor: colors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App bar ────────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            leading: IconButton(
              icon: Icon(
                PhosphorIconsRegular.caretLeft,
                color: colors.textPrimary,
              ),
              onPressed: () {
                HapticHelper.lightImpact();
                Navigator.of(context).pop();
              },
            ),
            title: Text(
              'Registro Akáshico',
              style: typo.h2.copyWith(fontSize: 16),
            ),
            centerTitle: true,
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── 1. Aurora header card ──────────────────────────
                  BentoCard(
                    hasAuroraEffect: true,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tool badge
                        if (record.tool != null)
                          _ToolBadge(
                            tool: record.tool!,
                            label: _toolLabels[record.tool] ?? record.tool!,
                            icon:
                                _toolIcons[record.tool] ??
                                PhosphorIconsRegular.star,
                          ),
                        if (record.tool != null) const SizedBox(height: 16),

                        // Title
                        Text(
                          record.title.isNotEmpty
                              ? record.title
                              : (record.tags.isNotEmpty
                                    ? '#${record.tags.first}'
                                    : 'Reflexão'),
                          style: typo.h1.copyWith(fontSize: 24, height: 1.2),
                        ),

                        const SizedBox(height: 12),

                        // Date + turn count
                        Row(
                          children: [
                            Icon(
                              PhosphorIconsRegular.calendarBlank,
                              size: 14,
                              color: colors.textSecondary.withValues(
                                alpha: 0.6,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _formatDate(record.date),
                              style: typo.caption.copyWith(
                                color: colors.textSecondary.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                            if (record.turnCount != null) ...[
                              const SizedBox(width: 16),
                              Icon(
                                PhosphorIconsRegular.chatCircle,
                                size: 14,
                                color: colors.textSecondary.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${record.turnCount} turnos',
                                style: typo.caption.copyWith(
                                  color: colors.textSecondary.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ).animate().fade(duration: 800.ms).slideY(begin: 0.1),

                  const SizedBox(height: 16),

                  // ── 2. Mood + Intensity section ────────────────────
                  if (record.mood != null)
                    BentoCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vibração Emocional',
                                style: typo.caption.copyWith(
                                  color: colors.textSecondary.withValues(
                                    alpha: 0.5,
                                  ),
                                  fontSize: 11,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  _MoodChip(
                                    mood: record.mood!,
                                    color: _moodColor(record.mood!),
                                    label:
                                        _moodLabels[record.mood!] ??
                                        record.mood!,
                                    icon:
                                        _moodIcons[record.mood!] ??
                                        PhosphorIconsRegular.smiley,
                                  ),
                                  if (record.emotionalIntensity != null) ...[
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _IntensityBar(
                                        intensity: record.emotionalIntensity!,
                                        color: _moodColor(record.mood!),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        )
                        .animate(delay: 100.ms)
                        .fade(duration: 800.ms)
                        .slideY(begin: 0.1),

                  if (record.mood != null) const SizedBox(height: 16),

                  // ── 3. Key Insight block ───────────────────────────
                  if (record.keyInsight != null &&
                      record.keyInsight!.isNotEmpty)
                    BentoCard(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                PhosphorIconsRegular.lightbulb,
                                size: 20,
                                color: colors.accentPrimary.withValues(
                                  alpha: 0.8,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Insight Principal',
                                      style: typo.caption.copyWith(
                                        color: colors.accentPrimary.withValues(
                                          alpha: 0.6,
                                        ),
                                        fontSize: 11,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      record.keyInsight!,
                                      style: typo.body.copyWith(
                                        color: colors.textPrimary.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontSize: 15,
                                        height: 1.5,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate(delay: 200.ms)
                        .fade(duration: 800.ms)
                        .slideY(begin: 0.1),

                  if (record.keyInsight != null &&
                      record.keyInsight!.isNotEmpty)
                    const SizedBox(height: 16),

                  // ── 4. Full snippet ────────────────────────────────
                  BentoCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Registro Completo',
                              style: typo.caption.copyWith(
                                color: colors.textSecondary.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 11,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              record.snippet,
                              style: typo.body.copyWith(
                                color: colors.textPrimary.withValues(
                                  alpha: 0.85,
                                ),
                                fontSize: 14,
                                height: 1.7,
                              ),
                            ),
                          ],
                        ),
                      )
                      .animate(delay: 300.ms)
                      .fade(duration: 800.ms)
                      .slideY(begin: 0.1),

                  const SizedBox(height: 16),

                  // ── 5. Tags ────────────────────────────────────────
                  if (record.tags.isNotEmpty)
                    Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: record.tags
                              .map((tag) => _TagChip(tag: tag))
                              .toList(),
                        )
                        .animate(delay: 400.ms)
                        .fade(duration: 800.ms)
                        .slideY(begin: 0.1),

                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Private widgets
// ═══════════════════════════════════════════════════════════════════════

class _ToolBadge extends StatelessWidget {
  final String tool;
  final String label;
  final IconData icon;

  const _ToolBadge({
    required this.tool,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = context.colors.accentSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.typography.caption.copyWith(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodChip extends StatelessWidget {
  final String mood;
  final Color color;
  final String label;
  final IconData icon;

  const _MoodChip({
    required this.mood,
    required this.color,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MoodChipPainter(color),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: context.typography.caption.copyWith(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                shadows: [
                  Shadow(color: color.withValues(alpha: 0.5), blurRadius: 4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodChipPainter extends CustomPainter {
  final Color baseColor;

  _MoodChipPainter(this.baseColor);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));

    final fill = Paint()..color = baseColor.withValues(alpha: 0.1);
    canvas.drawRRect(rrect, fill);

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = baseColor.withValues(alpha: 0.35);
    canvas.drawRRect(rrect, border);
  }

  @override
  bool shouldRepaint(covariant _MoodChipPainter old) =>
      old.baseColor != baseColor;
}

class _IntensityBar extends StatelessWidget {
  final double intensity;
  final Color color;

  const _IntensityBar({required this.intensity, required this.color});

  @override
  Widget build(BuildContext context) {
    final typo = context.typography;
    final pct = (intensity * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Intensidade',
              style: typo.caption.copyWith(
                color: context.colors.textSecondary.withValues(alpha: 0.5),
                fontSize: 10,
              ),
            ),
            Text(
              '$pct%',
              style: typo.caption.copyWith(
                color: color.withValues(alpha: 0.8),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                // Track
                Container(
                  decoration: BoxDecoration(
                    color: context.colors.bentoBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                // Fill
                FractionallySizedBox(
                  widthFactor: intensity.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.4),
                          color.withValues(alpha: 0.9),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  final String tag;

  const _TagChip({required this.tag});

  Color _tagColor(AppThemeColors colors) {
    final lower = tag.toLowerCase();
    if (lower.contains('catarse')) return Colors.amberAccent;
    if (lower.contains('clareza')) return Colors.cyanAccent;
    if (lower.contains('paz') || lower.contains('calma')) {
      return Colors.lightBlueAccent;
    }
    if (lower.contains('energia')) return Colors.orangeAccent;
    return colors.accentSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final color = _tagColor(context.colors);
    return CustomPaint(
      painter: _TagChipPainter(color),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          '#$tag',
          style: context.typography.caption.copyWith(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            shadows: [
              Shadow(color: color.withValues(alpha: 0.6), blurRadius: 4),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChipPainter extends CustomPainter {
  final Color baseColor;

  _TagChipPainter(this.baseColor);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));

    final fill = Paint()..color = baseColor.withValues(alpha: 0.08);
    canvas.drawRRect(rrect, fill);

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = baseColor.withValues(alpha: 0.3);
    canvas.drawRRect(rrect, border);
  }

  @override
  bool shouldRepaint(covariant _TagChipPainter old) =>
      old.baseColor != baseColor;
}
