import 'package:aether/utils/app_theme_extensions.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/data/models/akashic_record.dart';
import 'package:aether/widgets/bento_card.dart';

class AkashicArchiveList extends StatefulWidget {
  final List<AkashicRecord> records;
  final VoidCallback? onViewAll;
  final void Function(AkashicRecord)? onRecordTap;

  const AkashicArchiveList({
    super.key,
    required this.records,
    this.onViewAll,
    this.onRecordTap,
  });

  @override
  State<AkashicArchiveList> createState() => _AkashicArchiveListState();
}

class _AkashicArchiveListState extends State<AkashicArchiveList>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: BentoCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: GestureDetector(
                onTap: widget.onViewAll,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Arquivo Akáshico',
                      style: context.typography.h2.copyWith(
                        fontSize: 14,
                        color: context.colors.textPrimary.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                    Icon(
                      PhosphorIconsLight.caretRight,
                      size: 14,
                      color: context.colors.textSecondary.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: widget.records.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          "O vazio aguarda suas reflexões. Inicie uma conversa para preencher seu arquivo.",
                          textAlign: TextAlign.center,
                          style: context.typography.body.copyWith(
                            color: context.colors.textSecondary.withValues(
                              alpha: 0.5,
                            ),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )
                  : Stack(
                      children: [
                        ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(
                            left: 20,
                            right: 40,
                            bottom: 20,
                          ),
                          itemCount: widget.records.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final record = widget.records[index];
                            return _AkashicCard(
                              record: record,
                              animation: _glowController,
                              index: index,
                              onTap: widget.onRecordTap != null
                                  ? () => widget.onRecordTap!(record)
                                  : null,
                            );
                          },
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    context.colors.bentoBackground,
                                    context.colors.bentoBackground.withValues(
                                      alpha: 0,
                                    ),
                                  ],
                                ),
                              ),
                              child: const SizedBox(width: 28),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerRight,
                                  end: Alignment.centerLeft,
                                  colors: [
                                    context.colors.bentoBackground,
                                    context.colors.bentoBackground.withValues(
                                      alpha: 0,
                                    ),
                                  ],
                                ),
                              ),
                              child: const SizedBox(width: 36),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AkashicCard extends StatelessWidget {
  final AkashicRecord record;
  final Animation<double> animation;
  final int index;
  final VoidCallback? onTap;

  const _AkashicCard({
    required this.record,
    required this.animation,
    required this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _AkashicCardPainter(animation, index, context.colors),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            color: context.colors.bentoBackground.withValues(alpha: 0.12),
            child: SizedBox(
              width: 145,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _EtherealChip(
                      tag: record.tags.isNotEmpty
                          ? '#${record.tags.first}'
                          : '#Reflexão',
                    ),
                    const SizedBox(height: 10),
                    Text(
                      record.snippet,
                      style: context.typography.body.copyWith(
                        fontSize: 12,
                        height: 1.5,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      "${record.date.day.toString().padLeft(2, '0')}/${record.date.month.toString().padLeft(2, '0')}",
                      style: context.typography.caption.copyWith(
                        color: context.colors.textSecondary.withValues(
                          alpha: 0.5,
                        ),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painted tag chip (Tags Iluminadas com cores emocionais)
class _EtherealChip extends StatelessWidget {
  final String tag;

  const _EtherealChip({required this.tag});

  Color _getTagColor(AppThemeColors colors) {
    final lowerTag = tag.toLowerCase();
    if (lowerTag.contains('catarse')) return Colors.amberAccent;
    if (lowerTag.contains('clareza')) return Colors.cyanAccent;
    if (lowerTag.contains('paz') || lowerTag.contains('calma')) {
      return Colors.lightBlueAccent;
    }
    if (lowerTag.contains('energia')) return Colors.orangeAccent;
    return colors.accentSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final color = _getTagColor(context.colors);
    return CustomPaint(
      painter: _ChipPainter(color),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          tag,
          style: context.typography.caption.copyWith(
            color: color,
            fontSize: 10,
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

class _ChipPainter extends CustomPainter {
  final Color baseColor;

  _ChipPainter(this.baseColor);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));

    final Paint fill = Paint()..color = baseColor.withValues(alpha: 0.08);
    canvas.drawRRect(rrect, fill);

    final Paint border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = baseColor.withValues(alpha: 0.3);
    canvas.drawRRect(rrect, border);
  }

  @override
  bool shouldRepaint(covariant _ChipPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor;
  }
}

class _AkashicCardPainter extends CustomPainter {
  final Animation<double> animation;
  final int index;
  final AppThemeColors colors;

  final Paint _ambientGlow = Paint();
  final Paint _fill = Paint();
  final Paint _border = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  late final Color _ambientBase = colors.accentSecondary;
  late final Color _fillColor = colors.bentoBackground.withValues(alpha: 0.6);

  _AkashicCardPainter(this.animation, this.index, this.colors)
    : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));

    final phase = animation.value + (index * 0.25);
    final breath = sin(phase * pi * 2);

    final ambientAlpha = (0.03 + breath * 0.015).clamp(0.01, 0.06).toDouble();
    _ambientGlow.color = _ambientBase.withValues(alpha: ambientAlpha);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(2), const Radius.circular(22)),
      _ambientGlow,
    );
    _ambientGlow.color = _ambientBase.withValues(alpha: ambientAlpha * 0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(5), const Radius.circular(25)),
      _ambientGlow,
    );

    _fill.color = _fillColor;
    canvas.drawRRect(rrect, _fill);

    final borderAlpha = 0.08 + breath * 0.03;
    _border.shader = null;
    _border.color = colors.accentSecondary.withValues(alpha: borderAlpha);
    canvas.drawRRect(rrect, _border);
  }

  @override
  bool shouldRepaint(covariant _AkashicCardPainter oldDelegate) {
    return oldDelegate.index != index || oldDelegate.colors != colors;
  }
}
