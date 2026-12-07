import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/daily_loop.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/visual_motifs.dart';
import '../../widgets/warm_background.dart';
import '../crisis/crisis_screen.dart';

/// A sixty-second, private check-in. One entry per calendar day.
class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final TextEditingController _winController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  DailyCheckIn? _existing;
  int? _mood;
  int? _sleep;
  int? _energy;
  CheckInTrigger? _trigger;
  bool _loaded = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final state = AppScope.of(context);
    final existing = state.checkInForDay(dayKeyFor(DateTime.now()));
    if (existing == null) return;
    _existing = existing;
    _mood = existing.mood;
    _sleep = existing.sleep;
    _energy = existing.energy;
    _trigger = existing.trigger;
    _winController.text = existing.win;
  }

  @override
  void dispose() {
    _winController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _ready =>
      _mood != null && _sleep != null && _energy != null && _trigger != null;

  String get _saveHint {
    final missing = [
      if (_mood == null) 'mood',
      if (_sleep == null) 'sleep',
      if (_energy == null) 'energy',
      if (_trigger == null) 'a trigger',
    ];
    if (missing.isEmpty) return '';
    final list = missing.length == 1
        ? missing.single
        : '${missing.sublist(0, missing.length - 1).join(', ')} and ${missing.last}';
    return 'Still needed to save: $list.';
  }

  Future<void> _save() async {
    if (!_ready || _busy) return;
    setState(() => _busy = true);
    final now = DateTime.now();
    final entry = DailyCheckIn(
      dayKey: dayKeyFor(now),
      mood: _mood!,
      sleep: _sleep!,
      energy: _energy!,
      trigger: _trigger!,
      win: _winController.text.trim(),
      createdAt: _existing?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      await AppScope.of(context).saveCheckIn(entry);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your check-in: $error')),
      );
    }
  }

  Future<void> _delete() async {
    final existing = _existing;
    if (existing == null || _busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete today’s check-in?'),
        content: const Text(
          'This removes today’s mood, sleep, energy, trigger and note from '
          'this device. It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    await AppScope.of(context).deleteCheckIn(existing.dayKey);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void _openSupport() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final existing = _existing;
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        // The ambient wash picks up the chosen mood, softly, without turning
        // the page into a colour-coded score.
        topColor: _mood == null
            ? AppColors.glowSage
            : AppColors.moodGlow(_mood!),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 980;
              return Column(
                children: [
                  _CheckInTopBar(
                    wide: wide,
                    existing: existing,
                    onClose: () => Navigator.of(context).pop(),
                    onSupport: _openSupport,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: EdgeInsets.fromLTRB(
                        wide ? 56 : 20,
                        wide ? 38 : 24,
                        wide ? 56 : 20,
                        28,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionLabel('Today · ${formatLongDate(now)}'),
                              const SizedBox(height: 10),
                              Text(
                                existing == null
                                    ? 'How is today,\nreally?'
                                    : 'A moment to\nupdate today.',
                                style: AppTheme.display(
                                  30,
                                  height: 1.08,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                existing == null
                                    ? 'Mood, sleep, energy, one trigger and one '
                                          'small win. About a minute, no score, '
                                          'no performance.'
                                    : 'You already checked in today. Change '
                                          'anything that feels different; this '
                                          'replaces today’s entry.',
                                style: AppTheme.sans(
                                  13.5,
                                  color: AppColors.body,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  const Expanded(child: SectionLabel('Mood')),
                                  MoodFace(value: _mood, size: 30),
                                ],
                              ),
                              const SizedBox(height: 9),
                              _MoodPicker(
                                value: _mood,
                                onChanged: (value) =>
                                    setState(() => _mood = value),
                              ),
                              const SizedBox(height: 10),
                              _MorphText(
                                text: _mood == null
                                    ? 'Pick the one closest to today.'
                                    : moodLabel(_mood!),
                                style: AppTheme.sans(
                                  11.5,
                                  color: _mood == null
                                      ? AppColors.muted
                                      : AppColors.forestDeep,
                                  weight: _mood == null
                                      ? FontWeight.w400
                                      : FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 24),
                              _LevelCard(
                                label: 'Sleep',
                                icon: Icons.bedtime_outlined,
                                value: _sleep,
                                valueLabel: _sleep == null
                                    ? 'How did the night feel?'
                                    : sleepLabel(_sleep!),
                                lowLabel: 'Barely',
                                highLabel: 'Rested',
                                onChanged: (value) =>
                                    setState(() => _sleep = value),
                              ),
                              const SizedBox(height: 12),
                              _LevelCard(
                                label: 'Energy',
                                icon: Icons.battery_2_bar_outlined,
                                value: _energy,
                                valueLabel: _energy == null
                                    ? 'What do you have to give today?'
                                    : energyLabel(_energy!),
                                lowLabel: 'Empty',
                                highLabel: 'Full',
                                onChanged: (value) =>
                                    setState(() => _energy = value),
                              ),
                              const SizedBox(height: 24),
                              const SectionLabel(
                                'One thing that touched today',
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pick the closest. There is no wrong trigger.',
                                style: AppTheme.sans(
                                  11,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 9),
                              Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                children: [
                                  for (final trigger in CheckInTrigger.values)
                                    _TriggerPill(
                                      trigger: trigger,
                                      selected: _trigger == trigger,
                                      onTap: () =>
                                          setState(() => _trigger = trigger),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              const SectionLabel('One small win'),
                              const SizedBox(height: 4),
                              Text(
                                'Optional. “Got out of bed” counts. So does '
                                '“asked for help”.',
                                style: AppTheme.sans(
                                  11,
                                  color: AppColors.muted,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 9),
                              TextField(
                                controller: _winController,
                                maxLines: 3,
                                maxLength: 140,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: const InputDecoration(
                                  hintText: 'A sentence, a moment, or nothing at all.',
                                  counterStyle: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 10,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const SafetyNote(
                                text:
                                    'If today does not feel safe, please reach '
                                    'a real person now. This check-in can wait; '
                                    'your safety cannot.',
                                icon: Icons.favorite_border_rounded,
                                compact: true,
                              ),
                              const SizedBox(height: 20),
                              if (!_ready)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    _saveHint,
                                    style: AppTheme.sans(
                                      10.5,
                                      color: AppColors.muted,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              FilledButton.icon(
                                onPressed: _ready && !_busy ? _save : null,
                                icon: _busy
                                    ? const SizedBox(
                                        width: 17,
                                        height: 17,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.paper,
                                        ),
                                      )
                                    : const Icon(Icons.check_rounded, size: 18),
                                label: Text(
                                  existing == null
                                      ? 'Save my check-in'
                                      : 'Update today’s check-in',
                                ),
                              ),
                              const SizedBox(height: 4),
                              Center(
                                child: TextButton.icon(
                                  onPressed: _openSupport,
                                  icon: const Icon(
                                    Icons.open_in_new_rounded,
                                    size: 14,
                                  ),
                                  label: const Text('Talk to someone now'),
                                ),
                              ),
                              if (existing != null) ...[
                                const SizedBox(height: 2),
                                Center(
                                  child: TextButton(
                                    onPressed: _busy ? null : _delete,
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.clay,
                                    ),
                                    child: const Text(
                                      'Delete today’s check-in',
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 56 : 20,
                      0,
                      wide ? 56 : 20,
                      14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 12,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Saved on this device only  ·  Not a diagnosis or emergency service',
                            textAlign: TextAlign.center,
                            style: AppTheme.sans(10, color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CheckInTopBar extends StatelessWidget {
  const _CheckInTopBar({
    required this.wide,
    required this.existing,
    required this.onClose,
    required this.onSupport,
  });

  final bool wide;
  final DailyCheckIn? existing;
  final VoidCallback onClose;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 380;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    return Container(
      padding: EdgeInsets.fromLTRB(wide ? 32 : 10, 12, wide ? 26 : 12, 12),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
          ),
          const SizedBox(width: 2),
          if (compact && largeText)
            const BrandMark(size: 28)
          else
            BrandLockup(
              markSize: compact ? 28 : 32,
              wordmarkSize: compact ? 16 : 19,
            ),
          if (wide) ...[
            const SizedBox(width: 22),
            Container(width: 1, height: 24, color: AppColors.line),
            const SizedBox(width: 22),
            const Text(
              'DAILY CHECK-IN',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: AppColors.muted,
              ),
            ),
            const Spacer(),
            if (existing != null)
              Text(
                'CHECKED IN TODAY',
                style: AppTheme.sans(
                  9,
                  weight: FontWeight.w800,
                  color: AppColors.forest,
                  letterSpacing: 1.1,
                ),
              )
            else
              const SizedBox.shrink(),
          ] else
            const Spacer(),
          if (compact)
            IconButton(
              onPressed: onSupport,
              tooltip: 'Support',
              icon: const Icon(
                Icons.favorite_border_rounded,
                size: 18,
                color: AppColors.clay,
              ),
            )
          else
            TextButton.icon(
              onPressed: onSupport,
              icon: const Icon(Icons.favorite_border_rounded, size: 14),
              label: const Text('Support'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.clay,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 38),
                textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}

/// A quiet fade-and-rise for labels that change as a choice is made.
class _MorphText extends StatelessWidget {
  const _MorphText({
    required this.text,
    required this.style,
    this.textAlign = TextAlign.left,
    this.alignment = Alignment.topLeft,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.quick),
      switchInCurve: AppMotion.ease,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        children: [for (final child in previous) child, ?current],
      ),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        text,
        key: ValueKey(text),
        textAlign: textAlign,
        style: style,
      ),
    );
  }
}

class _MoodPicker extends StatelessWidget {
  const _MoodPicker({required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final icons = [
      Icons.sentiment_very_dissatisfied_outlined,
      Icons.sentiment_dissatisfied_outlined,
      Icons.sentiment_neutral_outlined,
      Icons.sentiment_satisfied_outlined,
      Icons.sentiment_very_satisfied_outlined,
    ];
    return Row(
      children: [
        for (var index = 0; index < 5; index++) ...[
          if (index > 0) const SizedBox(width: 5),
          Expanded(
            child: Semantics(
              button: true,
              selected: value == index + 1,
              label: 'Mood: ${moodLabel(index + 1)}',
              child: Builder(
                builder: (context) {
                  final selected = value == index + 1;
                  final tone = AppColors.moodTone(index + 1);
                  return AnimatedScale(
                    scale: selected ? 1.035 : 1,
                    duration: AppMotion.of(context, AppMotion.quick),
                    curve: AppMotion.emphasize,
                    child: AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.standard),
                      curve: AppMotion.ease,
                      decoration: BoxDecoration(
                        color: selected ? tone : AppColors.paper,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? tone : AppColors.line,
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: tone.withValues(alpha: 0.20),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ]
                            : null,
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => onChanged(index + 1),
                          splashColor:
                              (selected ? AppColors.paper : AppColors.sage)
                                  .withValues(alpha: 0.13),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Column(
                              children: [
                                Icon(
                                  icons[index],
                                  size: 22,
                                  color: selected
                                      ? AppColors.paper
                                      : Color.lerp(tone, AppColors.body, 0.32)!,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  shortMoodLabel(index + 1),
                                  style: AppTheme.sans(
                                    8.5,
                                    weight: FontWeight.w700,
                                    color: selected
                                        ? AppColors.paper
                                        : AppColors.body,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.valueLabel,
    required this.lowLabel,
    required this.highLabel,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final int? value;
  final String valueLabel;
  final String lowLabel;
  final String highLabel;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.forest),
              const SizedBox(width: 7),
              Text(
                label.toUpperCase(),
                style: AppTheme.sans(
                  9.5,
                  weight: FontWeight.w800,
                  color: AppColors.muted,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              Flexible(
                child: _MorphText(
                  text: valueLabel,
                  textAlign: TextAlign.right,
                  alignment: Alignment.topRight,
                  style: AppTheme.sans(
                    10.5,
                    weight: value == null ? FontWeight.w400 : FontWeight.w700,
                    color: value == null
                        ? AppColors.muted
                        : AppColors.moodTone(value!),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var index = 0; index < 5; index++) ...[
                if (index > 0) const SizedBox(width: 5),
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: value == index + 1,
                    label: '$label: ${index + 1} of 5',
                    child: Builder(
                      builder: (context) {
                        final selected = value == index + 1;
                        final tone = AppColors.moodTone(index + 1);
                        return AnimatedScale(
                          scale: selected ? 1.045 : 1,
                          duration: AppMotion.of(context, AppMotion.quick),
                          curve: AppMotion.emphasize,
                          child: AnimatedContainer(
                            duration: AppMotion.of(context, AppMotion.standard),
                            curve: AppMotion.ease,
                            height: 42,
                            decoration: BoxDecoration(
                              color: selected ? tone : AppColors.sageSoft,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? tone
                                    : AppColors.sage.withValues(alpha: 0.22),
                              ),
                            ),
                            child: Material(
                              type: MaterialType.transparency,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => onChanged(index + 1),
                                splashColor:
                                    (selected
                                            ? AppColors.paper
                                            : AppColors.sage)
                                        .withValues(alpha: 0.13),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: AppTheme.sans(
                                      12,
                                      weight: FontWeight.w700,
                                      color: selected
                                          ? AppColors.paper
                                          : AppColors.forestDeep,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Text(lowLabel, style: AppTheme.sans(9, color: AppColors.muted)),
              const Spacer(),
              Text(highLabel, style: AppTheme.sans(9, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _TriggerPill extends StatelessWidget {
  const _TriggerPill({
    required this.trigger,
    required this.selected,
    required this.onTap,
  });

  final CheckInTrigger trigger;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: trigger.label,
      child: AnimatedScale(
        scale: selected ? 1.02 : 1,
        duration: AppMotion.of(context, AppMotion.quick),
        curve: AppMotion.emphasize,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.standard),
          curve: AppMotion.ease,
          decoration: BoxDecoration(
            color: selected ? AppColors.forest : AppColors.paper,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppColors.forest : AppColors.line,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: onTap,
              splashColor: (selected ? AppColors.paper : AppColors.sage)
                  .withValues(alpha: 0.13),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: AppColors.paper,
                      ),
                      const SizedBox(width: 5),
                    ],
                    Flexible(
                      child: Text(
                        trigger.shortLabel,
                        softWrap: true,
                        style: AppTheme.sans(
                          11.5,
                          weight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected ? AppColors.paper : AppColors.ink,
                        ),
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
