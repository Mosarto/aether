import 'package:aether/data/models/chat_session.dart';
import 'package:aether/data/repositories/chat_repository.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:aether/utils/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:aether/utils/haptic_helper.dart';
import 'package:aether/data/models/akashic_record.dart';
import 'package:aether/data/repositories/summary_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aether/widgets/aether_sparkle_icon.dart';
import 'package:aether/screens/akashic_detail/akashic_detail_screen.dart';
import 'package:aether/screens/chat/reflection_chat_screen.dart';

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<List<AkashicRecord>>(
      stream: SummaryRepository().streamSummaries(user.uid),
      builder: (context, snapshot) {
        List<AkashicRecord> records = [];

        if (snapshot.hasData) {
          records = snapshot.data!;
        }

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
                      "Arquivos Akáshicos",
                      style: context.typography.h1.copyWith(fontSize: 28),
                    ).animate().fade().slideY(begin: -0.1),
                    const SizedBox(height: 8),
                    Text(
                      records.isEmpty
                          ? "Um vasto espaço a ser explorado."
                          : "O eco das suas reflexões passadas no vazio.",
                      style: context.typography.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ).animate(delay: 100.ms).fade().slideY(begin: -0.1),
                  ],
                ),
              ),
            ),

            if (records.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 48),
                      Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  context.colors.accentPrimary.withValues(
                                    alpha: 0.15,
                                  ),
                                  Colors.transparent,
                                ],
                                stops: const [0.2, 1.0],
                              ),
                            ),
                            child: AetherSparkleIcon(
                              size: 48,
                              color: context.colors.accentPrimary.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          )
                          .animate(
                            onPlay: (controller) =>
                                controller.repeat(reverse: true),
                          )
                          .scaleXY(end: 1.05, duration: 3.seconds)
                          .fadeIn(duration: 1.seconds),
                      const SizedBox(height: 24),
                      Text(
                        "O Vazio Aguarda",
                        style: context.typography.h2.copyWith(fontSize: 22),
                        textAlign: TextAlign.center,
                      ).animate(delay: 200.ms).fade().slideY(begin: 0.1),
                      const SizedBox(height: 16),
                      Text(
                        "As abstrações de suas conversas mais profundas com Nyx formarão constelações aqui. Interaja para dar forma ao seu universo.",
                        style: context.typography.body.copyWith(
                          color: context.colors.textSecondary.withValues(
                            alpha: 0.6,
                          ),
                          height: 1.6,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ).animate(delay: 300.ms).fade().slideY(begin: 0.1),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: _HeroHistoryBentoCard(record: records[0], delay: 200),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.85,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final record = records[index + 1];
                    return _SquareHistoryBentoCard(
                      record: record,
                      delay: 300 + (index * 100),
                    );
                  }, childCount: records.length - 1),
                ),
              ),
            ],

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Text(
                  "Conversas com Nyx",
                  style: context.typography.h2.copyWith(fontSize: 20),
                ).animate().fade().slideY(begin: 0.1),
              ),
            ),

            SliverToBoxAdapter(
              child: StreamBuilder<List<ChatSession>>(
                stream: ChatRepository().streamSessions(user.uid),
                builder: (context, convSnapshot) {
                  if (convSnapshot.connectionState == ConnectionState.waiting &&
                      !convSnapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final conversations = convSnapshot.data ?? [];

                  if (conversations.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.colors.bentoBackground.withValues(
                            alpha: 0.72,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: context.colors.bentoBorder,
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              PhosphorIconsRegular.chats,
                              color: context.colors.accentPrimary.withValues(
                                alpha: 0.6,
                              ),
                              size: 32,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Nenhuma conversa ainda",
                              style: context.typography.body.copyWith(
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fade().slideY(begin: 0.1),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: conversations.length,
                    itemBuilder: (context, index) {
                      final session = conversations[index];
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: 12,
                          left: 16,
                          right: 16,
                        ),
                        child:
                            Dismissible(
                                  key: ValueKey(session.id),
                                  direction: DismissDirection.endToStart,
                                  confirmDismiss: (direction) async {
                                    HapticHelper.lightImpact();
                                    return await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        backgroundColor:
                                            context.colors.bentoBackground,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            24,
                                          ),
                                          side: BorderSide(
                                            color: context.colors.bentoBorder,
                                          ),
                                        ),
                                        title: Text(
                                          "Apagar conversa?",
                                          style: context.typography.h2,
                                        ),
                                        content: Text(
                                          "Esta ação não pode ser desfeita.",
                                          style: context.typography.body
                                              .copyWith(
                                                color: context
                                                    .colors
                                                    .textSecondary,
                                              ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(
                                              context,
                                            ).pop(false),
                                            child: Text(
                                              "Cancelar",
                                              style: context.typography.body,
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(true),
                                            child: Text(
                                              "Apagar",
                                              style: context.typography.body
                                                  .copyWith(
                                                    color: context
                                                        .colors
                                                        .errorPrimary,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  onDismissed: (direction) async {
                                    try {
                                      await FirebaseFirestore.instance
                                          .collection('users')
                                          .doc(user.uid)
                                          .collection('chat_sessions')
                                          .doc(session.id)
                                          .delete();
                                    } catch (_) {}
                                  },
                                  background: Container(
                                    decoration: BoxDecoration(
                                      color: context.colors.errorPrimary
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 24),
                                    child: Icon(
                                      PhosphorIconsRegular.trash,
                                      color: context.colors.errorPrimary,
                                    ),
                                  ),
                                  child: _ConversationItem(session: session),
                                )
                                .animate(delay: (100 * index).ms)
                                .fade()
                                .slideY(begin: 0.1),
                      );
                    },
                  );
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

class _HeroHistoryBentoCard extends StatefulWidget {
  final AkashicRecord record;
  final int delay;

  const _HeroHistoryBentoCard({required this.record, required this.delay});

  @override
  State<_HeroHistoryBentoCard> createState() => _HeroHistoryBentoCardState();
}

class _HeroHistoryBentoCardState extends State<_HeroHistoryBentoCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        HapticHelper.lightImpact();
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                AkashicDetailScreen(record: widget.record),
            transitionsBuilder: (context, a, secondaryAnimation, child) =>
                FadeTransition(opacity: a, child: child),
          ),
        );
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.bentoBackground.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.colors.bentoBorder, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        widget.record.title.isNotEmpty
                            ? widget.record.title
                            : (widget.record.tags.isNotEmpty
                                  ? '#${widget.record.tags.first}'
                                  : '#Reflexão'),
                        style: context.typography.h2.copyWith(fontSize: 20),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${widget.record.date.day.toString().padLeft(2, '0')}/${widget.record.date.month.toString().padLeft(2, '0')}",
                      style: context.typography.caption.copyWith(
                        fontSize: 12,
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.record.snippet,
                  style: context.typography.body.copyWith(
                    fontSize: 14,
                    color: context.colors.textSecondary,
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ).animate(delay: widget.delay.ms).fade().slideY(begin: 0.1),
    );
  }
}

class _ConversationItem extends StatefulWidget {
  final ChatSession session;

  const _ConversationItem({required this.session});

  @override
  State<_ConversationItem> createState() => _ConversationItemState();
}

class _ConversationItemState extends State<_ConversationItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        HapticHelper.lightImpact();
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                ReflectionChatScreen(sessionId: widget.session.id),
            transitionsBuilder: (context, a, secondaryAnimation, child) =>
                FadeTransition(opacity: a, child: child),
          ),
        );
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.bentoBackground.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.colors.bentoBorder, width: 1),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (widget.session.title != null &&
                              widget.session.title!.isNotEmpty)
                          ? widget.session.title!
                          : "Conversa",
                      style: context.typography.h2.copyWith(fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${widget.session.startedAt.day.toString().padLeft(2, '0')}/${widget.session.startedAt.month.toString().padLeft(2, '0')}",
                      style: context.typography.caption.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                PhosphorIconsRegular.caretRight,
                color: context.colors.textSecondary.withValues(alpha: 0.5),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SquareHistoryBentoCard extends StatefulWidget {
  final AkashicRecord record;
  final int delay;

  const _SquareHistoryBentoCard({required this.record, required this.delay});

  @override
  State<_SquareHistoryBentoCard> createState() =>
      _SquareHistoryBentoCardState();
}

class _SquareHistoryBentoCardState extends State<_SquareHistoryBentoCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        setState(() => _isPressed = false);
        HapticHelper.lightImpact();
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                AkashicDetailScreen(record: widget.record),
            transitionsBuilder: (context, a, secondaryAnimation, child) =>
                FadeTransition(opacity: a, child: child),
          ),
        );
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.bentoBackground.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.colors.bentoBorder, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${widget.record.date.day.toString().padLeft(2, '0')}/${widget.record.date.month.toString().padLeft(2, '0')}",
                  style: context.typography.caption.copyWith(
                    fontSize: 11,
                    color: context.colors.textSecondary.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.record.title.isNotEmpty
                      ? widget.record.title
                      : (widget.record.tags.isNotEmpty
                            ? '#${widget.record.tags.first}'
                            : '#Reflexão'),
                  style: context.typography.h2.copyWith(
                    fontSize: 16,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Text(
                  widget.record.snippet,
                  style: context.typography.body.copyWith(
                    fontSize: 13,
                    color: context.colors.textSecondary.withValues(alpha: 0.8),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ).animate(delay: widget.delay.ms).fade().slideY(begin: 0.1),
    );
  }
}
