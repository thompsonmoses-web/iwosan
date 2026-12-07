import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/companion_engine.dart';
import '../../models/daily_loop.dart';
import '../../models/intake.dart';
import '../../models/mission_library.dart';
import '../../state/app_scope.dart';
import '../../widgets/botanical_art.dart';
import '../../widgets/brand.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/practice_sheet.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import '../../widgets/visual_motifs.dart';
import '../crisis/crisis_screen.dart';

const _starterPrompts = [
  'I can’t sleep',
  'I feel overwhelmed',
  'I feel alone',
  'I need to get this out',
];

/// A rule-based, bounded companion. Conversation memory lasts only while this
/// screen is alive; nothing is sent to a model or saved to storage.
class CompanionScreen extends StatefulWidget {
  const CompanionScreen({
    super.key,
    required this.onOpenPath,
    required this.onOpenHome,
  });

  final VoidCallback onOpenPath;
  final VoidCallback onOpenHome;

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _endKey = GlobalKey();

  final List<_ChatMessage> _messages = [];
  List<String> _followUps = _starterPrompts;
  bool _initialised = false;
  bool _typing = false;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onDraftChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppScope.of(context);
    final intake = state.intake;
    if (!_initialised && intake != null) {
      _initialised = true;
      final todayCheckIn = state.checkInForDay(dayKeyFor(DateTime.now()));
      _messages.add(
        _ChatMessage.companion(
          companionOpening(intake: intake, checkIn: todayCheckIn),
          followUps: _starterPrompts,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onDraftChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onDraftChanged() {
    if (mounted) setState(() {});
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _endKey.currentContext;
      if (context == null) return;
      Scrollable.ensureVisible(
        context,
        duration: AppMotion.of(context, AppMotion.standard),
        curve: AppMotion.ease,
        alignment: 1,
      );
    });
  }

  Future<void> _send(String raw) async {
    final message = raw.trim();
    if (message.isEmpty || _typing || _paused) return;
    final state = AppScope.of(context);
    final intake = state.intake;
    if (intake == null) return;
    final checkIn = state.checkInForDay(dayKeyFor(DateTime.now()));

    setState(() {
      _messages.add(_ChatMessage.user(message));
      _typing = true;
      _followUps = const [];
      _controller.clear();
    });
    _scrollToBottom();

    final risk = assessCompanionRisk(message);
    if (risk.isRed) {
      setState(() {
        _typing = false;
        _paused = true;
        _messages.add(
          const _ChatMessage.companion(
            'I’m pausing here because your safety matters more than this '
            'chat. Please use the support screen now. A real person can help.',
            followUps: [],
          ),
        );
      });
      _scrollToBottom();
      await Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const CrisisScreen()));
      return;
    }

    final reply = companionReply(
      message: message,
      intake: intake,
      checkIn: checkIn,
    );

    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _typing = false;
      _messages.add(
        _ChatMessage.companion(
          reply.text,
          missionIds: reply.missionIds,
          followUps: reply.followUps,
          boundary: reply.boundary,
          offerHumanSupport: reply.offerHumanSupport,
        ),
      );
      _followUps = reply.followUps;
    });
    _scrollToBottom();
  }

  Future<void> _clearConversation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.paper,
        title: const Text('Start a fresh chat?'),
        content: const Text(
          'This conversation will disappear. Nothing has been saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Start fresh'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final state = AppScope.of(context);
    final intake = state.intake;
    if (intake == null) return;
    final checkIn = state.checkInForDay(dayKeyFor(DateTime.now()));
    setState(() {
      _paused = false;
      _typing = false;
      _followUps = _starterPrompts;
      _controller.clear();
      _messages
        ..clear()
        ..add(
          _ChatMessage.companion(
            companionOpening(intake: intake, checkIn: checkIn),
            followUps: _starterPrompts,
          ),
        );
    });
  }

  Future<void> _openSupport() async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const CrisisScreen()));
  }

  Future<void> _startPractice(PathMission mission) async {
    final completed = await showPracticeSheet(context, mission: mission);
    if (completed != true || !mounted) return;

    final state = AppScope.of(context);
    final today = dayKeyFor(DateTime.now());
    final existing = state.missionRecordForDay(today);
    final activeWeek = unlockedWeek(
      state.missionRecords.values,
      state.weeklyReviews,
    );
    final sameMission =
        existing != null &&
        (existing.missionId == mission.id ||
            existing.baseMissionId == mission.id);
    final canRecord =
        mission.week == activeWeek && (existing == null || sameMission);

    if (canRecord) {
      await state.saveMissionRecord(
        DayMissionRecord(
          dayKey: today,
          missionId: mission.id,
          baseMissionId: existing?.baseMissionId ?? mission.id,
          week: mission.week,
          status: MissionStatus.done,
          updatedAt: DateTime.now(),
        ),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          canRecord
              ? 'Practice saved. That counts.'
              : 'Practice saved. This one sits outside today’s path step.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showBoundaries(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel('Bounded by design'),
            const SizedBox(height: 10),
            Text(
              'How the companion stays safe',
              style: AppTheme.display(28, height: 1.1),
            ),
            const SizedBox(height: 10),
            Text(
              'The companion is a thinking partner, not a clinician. Its '
              'boundaries are part of the product, not an afterthought.',
              style: AppTheme.sans(13.5, color: AppColors.body, height: 1.55),
            ),
            const SizedBox(height: 18),
            const _Boundary(
              icon: Icons.block_rounded,
              title: 'No diagnosis or medication advice',
              body: 'It will not name a condition, suggest a dose, or replace a clinician.',
            ),
            const _Boundary(
              icon: Icons.person_off_outlined,
              title: 'No pretending to be human',
              body: 'It will not claim to be a therapist, guide, or emergency service.',
            ),
            const _Boundary(
              icon: Icons.favorite_border_rounded,
              title: 'No romantic or sexual roleplay',
              body:
                  'It will refuse and redirect to a healthier form of support.',
            ),
            const _Boundary(
              icon: Icons.health_and_safety_outlined,
              title: 'Risk pauses the conversation',
              body: 'If there is a signal of immediate danger, the static crisis screen takes over.',
              isLast: true,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('I understand'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final intake = state.intake;

    final header = PageHeader(
      eyebrow: 'Bounded AI support',
      title: 'Companion',
      subtitle: 'A bounded, private space to think out loud.',
    );

    return LayoutBuilder(
      builder: (context, viewport) {
        final horizontal = viewport.maxWidth >= 1150
            ? 52.0
            : viewport.maxWidth >= 700
            ? 34.0
            : 20.0;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final contentWidth = viewport.maxWidth - horizontal * 2;
        final wide = contentWidth >= 900 && textScale < 1.35;

        if (!wide) {
          return AppPage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 26),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 840),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeSlideIn(
                          delay: AppMotion.stagger(1),
                          child: _buildChatCard(context, intake),
                        ),
                        const SizedBox(height: 16),
                        FadeSlideIn(
                          delay: AppMotion.stagger(2),
                          child: _buildSupportStack(context, intake),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(horizontal, 30, horizontal, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                children: [
                  header,
                  const SizedBox(height: 26),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: FadeSlideIn(
                            delay: AppMotion.stagger(1),
                            child: _buildChatCard(context, intake, fill: true),
                          ),
                        ),
                        const SizedBox(width: 22),
                        SizedBox(
                          width: 300,
                          child: FadeSlideIn(
                            delay: AppMotion.stagger(2),
                            child: _CompanionSidePanel(
                              hasIntake: intake != null,
                              fill: true,
                              onOpenSupport: _openSupport,
                              onShowBoundaries: () => _showBoundaries(context),
                              onClearConversation: _clearConversation,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSupportStack(BuildContext context, IntakeRecord? intake) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SafetyNote(
          text:
              'No diagnosis, medication advice, crisis counselling, '
              'or romantic roleplay. If risk is detected, the '
              'companion pauses and the static crisis screen takes '
              'over.',
          icon: Icons.health_and_safety_outlined,
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final safety = OutlinedButton.icon(
              onPressed: () => _showBoundaries(context),
              icon: const Icon(Icons.tune_rounded, size: 17),
              label: const Text('How it stays safe'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: AppColors.forest,
                side: const BorderSide(color: AppColors.line),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            );
            final human = FilledButton.icon(
              onPressed: _openSupport,
              icon: const Icon(Icons.support_agent_rounded, size: 17),
              label: const Text('Talk to a human'),
            );

            if (constraints.maxWidth < 560) {
              return Column(
                children: [
                  SizedBox(width: double.infinity, child: safety),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: human),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: safety),
                const SizedBox(width: 10),
                Expanded(child: human),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'A real person is one tap away. Escalating is a success, not a failure.',
            textAlign: TextAlign.center,
            style: AppTheme.sans(10.5, color: AppColors.muted),
          ),
        ),
        if (intake != null) ...[
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: _clearConversation,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.muted,
                textStyle: AppTheme.sans(10.5, weight: FontWeight.w700),
              ),
              child: const Text('Clear this conversation'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildChatCard(
    BuildContext context,
    IntakeRecord? intake, {
    bool fill = false,
  }) {
    final messageList = intake == null
        ? const SizedBox.shrink()
        : Column(
            children: [
              for (final message in _messages)
                FadeSlideIn(
                  key: ObjectKey(message),
                  offset: const Offset(0, 0.018),
                  child: _ChatBubble(
                    message: message,
                    intake: intake,
                    onOpenPath: widget.onOpenPath,
                    onOpenSupport: _openSupport,
                    onStartPractice: _startPractice,
                  ),
                ),
              if (_typing)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                    decoration: BoxDecoration(
                      color: AppColors.sageSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Semantics(
                      label: 'Choosing a gentle next step',
                      liveRegion: true,
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              'Choosing a gentle next step',
                              softWrap: true,
                              style: AppTheme.sans(
                                12,
                                color: AppColors.forestDeep,
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          const TypingDots(),
                        ],
                      ),
                    ),
                  ),
                ),
              SizedBox(key: _endKey, height: 1),
            ],
          );

    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 16, 14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 300;
                const tag = Tag(
                  text: 'Session only',
                  color: AppColors.body,
                  background: AppColors.cream,
                );
                return Row(
                  children: [
                    const CompanionGlow(size: 46, child: BrandMark(size: 30)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ìwòsàn Companion',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.sans(
                              13,
                              weight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          Text(
                            'A thinking partner, not a therapist',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.sans(10.5, color: AppColors.muted),
                          ),
                          if (compact) ...[const SizedBox(height: 6), tag],
                        ],
                      ),
                    ),
                    if (!compact) ...[const SizedBox(width: 8), tag],
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          if (intake == null)
            _buildLocked(context)
          else ...[
            if (_messages.every((message) => !message.isUser))
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('Start where you are'),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final prompt in _starterPrompts)
                          _StarterChip(
                            label: prompt,
                            onTap: () => _send(prompt),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            if (fill)
              Expanded(
                child: ClipRect(
                  child: Stack(
                    children: [
                      Positioned(
                        right: -72,
                        bottom: -96,
                        child: IgnorePointer(
                          child: SizedBox(
                            width: 320,
                            height: 320,
                            child: const Stack(
                              alignment: Alignment.center,
                              children: [
                                _ChatArc(size: 320, alpha: 0.065),
                                _ChatArc(size: 236, alpha: 0.045),
                                _ChatArc(size: 154, alpha: 0.03),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 2),
                          child: messageList,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 2),
                child: messageList,
              ),
            if (_paused) _buildPaused() else _buildComposer(),
          ],
        ],
      ),
    );
  }

  Widget _buildLocked(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BotanicalArt(scene: BotanicalScene.companion, width: 104),
          const SizedBox(height: 10),
          Text(
            'The companion opens after intake.',
            style: AppTheme.sans(
              15,
              weight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'A five-minute intake gives it enough context to stay relevant and '
            'safe. It uses short, pre-written replies and never diagnoses.',
            style: AppTheme.sans(12.5, color: AppColors.body, height: 1.5),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: widget.onOpenHome,
            icon: const Icon(Icons.arrow_back_rounded, size: 17),
            label: const Text('Go to Home'),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer() {
    final canSend = !_typing && _controller.text.trim().isNotEmpty && !_paused;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        children: [
          if (_followUps.isNotEmpty &&
              _messages.any((message) => message.isUser))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final followUp in _followUps)
                      _StarterChip(
                        label: followUp,
                        onTap: () => _send(followUp),
                      ),
                  ],
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 5, 6, 5),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('companion-input'),
                    controller: _controller,
                    focusNode: _focusNode,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 600,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(_controller.text),
                    style: AppTheme.sans(
                      13,
                      color: AppColors.ink,
                      height: 1.45,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Say what’s on your mind…',
                      hintStyle: AppTheme.sans(12.5, color: AppColors.muted),
                      counterText: '',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filled(
                  key: const Key('companion-send'),
                  onPressed: canSend ? () => _send(_controller.text) : null,
                  tooltip: 'Send message',
                  icon: _typing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.paper,
                          ),
                        )
                      : const Icon(Icons.arrow_upward_rounded, size: 19),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    foregroundColor: AppColors.paper,
                    disabledBackgroundColor: AppColors.line,
                    disabledForegroundColor: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 12,
                color: AppColors.muted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Session only. No message is sent to a model or saved.',
                  style: AppTheme.sans(10, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaused() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Conversation paused for safety',
            style: AppTheme.sans(
              13,
              weight: FontWeight.w700,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Please let a real person in. You can reopen support at any time, '
            'or start a fresh conversation when you are ready.',
            style: AppTheme.sans(11.5, color: AppColors.body, height: 1.45),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _openSupport,
                icon: const Icon(Icons.support_agent_rounded, size: 16),
                label: const Text('Open support'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: _clearConversation,
                child: const Text('Start fresh'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompanionSidePanel extends StatelessWidget {
  const _CompanionSidePanel({
    required this.hasIntake,
    required this.onOpenSupport,
    required this.onShowBoundaries,
    required this.onClearConversation,
    this.fill = false,
  });

  final bool hasIntake;
  final bool fill;
  final VoidCallback onOpenSupport;
  final VoidCallback onShowBoundaries;
  final VoidCallback onClearConversation;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(18),
      radius: 20,
      shadow: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final showQuote =
              fill && constraints.maxHeight >= 450 && textScale < 1.2;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.sageSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 17,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Private by design',
                          style: AppTheme.sans(
                            12.5,
                            weight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'This conversation lives only in this tab. Close it and it disappears.',
                          style: AppTheme.sans(
                            10.5,
                            color: AppColors.body,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Text(
                'A real person is one tap away.',
                style: AppTheme.sans(
                  12.5,
                  weight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Escalating is a success, not a failure. A guide can help you make sense of what you are carrying.',
                style: AppTheme.sans(10.5, color: AppColors.body, height: 1.45),
              ),
              const SizedBox(height: 11),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onOpenSupport,
                  icon: const Icon(Icons.support_agent_rounded, size: 16),
                  label: const Text('Talk to a human'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 7),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onShowBoundaries,
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: const Text('How it stays safe'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    foregroundColor: AppColors.forest,
                    side: const BorderSide(color: AppColors.line),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              if (showQuote) ...[
                const Spacer(),
                Container(
                  width: 22,
                  height: 2,
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                const SectionLabel('A quiet reminder'),
                const SizedBox(height: 8),
                Text(
                  'You can set it down here for a moment.',
                  style: AppTheme.display(
                    18,
                    color: AppColors.ink,
                    height: 1.3,
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
              ] else if (fill) ...[
                const Spacer(),
              ] else ...[
                const SizedBox(height: 10),
              ],
              if (hasIntake) ...[
                if (fill) ...[
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                ],
                TextButton(
                  onPressed: onClearConversation,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.muted,
                    textStyle: AppTheme.sans(10.5, weight: FontWeight.w700),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    minimumSize: const Size(0, 40),
                  ),
                  child: const Text('Clear this conversation'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage.user(this.text)
    : isUser = true,
      missionIds = const [],
      followUps = const [],
      boundary = CompanionBoundary.none,
      offerHumanSupport = false;

  const _ChatMessage.companion(
    this.text, {
    this.missionIds = const [],
    this.followUps = const [],
    this.boundary = CompanionBoundary.none,
    this.offerHumanSupport = false,
  }) : isUser = false;

  final String text;
  final bool isUser;
  final List<String> missionIds;
  final List<String> followUps;
  final CompanionBoundary boundary;
  final bool offerHumanSupport;
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.intake,
    required this.onOpenPath,
    required this.onOpenSupport,
    required this.onStartPractice,
  });

  final _ChatMessage message;
  final IntakeRecord intake;
  final VoidCallback onOpenPath;
  final VoidCallback onOpenSupport;
  final ValueChanged<PathMission> onStartPractice;

  String _boundaryLabel(CompanionBoundary boundary) {
    return switch (boundary) {
      CompanionBoundary.diagnosis => 'No diagnosis',
      CompanionBoundary.medication => 'No medication advice',
      CompanionBoundary.romance => 'A boundaried space',
      CompanionBoundary.legalFinancial => 'No legal or money advice',
      CompanionBoundary.impersonation => 'Not a human',
      CompanionBoundary.none => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          margin: const EdgeInsets.only(bottom: 12, left: 44),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: const BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            message.text,
            style: AppTheme.sans(12.5, color: AppColors.paper, height: 1.5),
          ),
        ),
      );
    }

    final mission = message.missionIds.isEmpty
        ? null
        : companionMission(intake, message.missionIds.first);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        margin: const EdgeInsets.only(bottom: 12, right: 24),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          color: AppColors.sageSoft,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
          border: Border.all(color: AppColors.sage.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.boundary != CompanionBoundary.none) ...[
              Tag(
                text: _boundaryLabel(message.boundary),
                color: AppColors.clay,
                background: AppColors.claySoft,
                icon: Icons.block_rounded,
              ),
              const SizedBox(height: 7),
            ],
            Text(
              message.text,
              style: AppTheme.sans(
                12.5,
                color: AppColors.forestDeep,
                height: 1.5,
              ),
            ),
            if (mission != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                decoration: BoxDecoration(
                  color: AppColors.paper.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: onOpenPath,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.alt_route_rounded,
                              size: 14,
                              color: AppColors.forest,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Try on your path: ${mission.title}',
                                style: AppTheme.sans(
                                  10.5,
                                  weight: FontWeight.w700,
                                  color: AppColors.forest,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () => onStartPractice(mission),
                          icon: const Icon(Icons.play_arrow_rounded, size: 16),
                          label: const Text('Start this practice'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: AppTheme.sans(
                              10.5,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${mission.minutes} min · guided',
                          style: AppTheme.sans(10, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (message.offerHumanSupport) ...[
              const SizedBox(height: 9),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(11, 9, 8, 9),
                decoration: BoxDecoration(
                  color: AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.favorite_border_rounded,
                      size: 14,
                      color: AppColors.amber,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'This is a moment to let a person in.',
                        style: AppTheme.sans(10.5, color: AppColors.forestDeep),
                      ),
                    ),
                    TextButton(
                      onPressed: onOpenSupport,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.clay,
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        textStyle: AppTheme.sans(10.5, weight: FontWeight.w800),
                      ),
                      child: const Text('Support'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StarterChip extends StatelessWidget {
  const _StarterChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.paper,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.sage.withValues(alpha: 0.13),
          hoverColor: AppColors.sageSoft.withValues(alpha: 0.72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Text(
              label,
              style: AppTheme.sans(
                10.5,
                weight: FontWeight.w700,
                color: AppColors.body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Boundary extends StatelessWidget {
  const _Boundary({
    required this.icon,
    required this.title,
    required this.body,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 17, color: AppColors.forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.sans(
                    12.5,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: AppTheme.sans(
                    11.5,
                    color: AppColors.body,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatArc extends StatelessWidget {
  const _ChatArc({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.gold.withValues(alpha: alpha)),
        ),
      ),
    );
  }
}
