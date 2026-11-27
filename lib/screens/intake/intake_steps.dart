import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/intake.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import 'intake_widgets.dart';

class IntakeIntroStep extends StatelessWidget {
  const IntakeIntroStep({
    super.key,
    required this.onBegin,
    required this.onClose,
  });

  final VoidCallback onBegin;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Container(
            decoration: const BoxDecoration(gradient: AppGradients.forest),
            child: Stack(
              children: [
                const Positioned(
                  right: -70,
                  bottom: -110,
                  child: SizedBox(
                    width: 320,
                    height: 320,
                    child: CustomPaint(painter: _MapRingPainter()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PERSONAL WELLNESS MAP',
                        style: AppTheme.sans(
                          9.5,
                          weight: FontWeight.w800,
                          color: AppColors.sageLight,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'A map,\nnot a label.',
                        style: AppTheme.display(
                          42,
                          color: AppColors.paper,
                          height: 1.0,
                          letterSpacing: -1.3,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 470),
                        child: Text(
                          'Nine short steps. About five minutes. We will ask '
                          'what has been heavy, how you would like support, '
                          'and what a gentle first week could look like.',
                          style: AppTheme.sans(
                            13.5,
                            color: AppColors.paper.withValues(alpha: 0.76),
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: const [
                          _IntroTag('No diagnosis'),
                          _IntroTag('No real name'),
                          _IntroTag('Stored on this device'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const _IntroPoint(
          icon: Icons.cloud_outlined,
          title: 'Name the weather',
          body:
              'A few questions about what is weighing on you and how long it '
              'has been there.',
        ),
        const _IntroPoint(
          icon: Icons.alt_route_rounded,
          title: 'Choose a starting rhythm',
          body:
              'Your time, language, faith lens and support preference shape '
              'the first four weeks.',
        ),
        const _IntroPoint(
          icon: Icons.favorite_border_rounded,
          title: 'Keep a human nearby',
          body:
              'If anything suggests you need more than this app, we will put '
              'real support in front of you.',
        ),
        const SizedBox(height: 18),
        IntakeStepActions(
          label: 'Begin my intake',
          onPressed: onBegin,
          note: const IntakeNote(
            text:
                'This is a wellness check, not a diagnosis or emergency '
                'service. You can leave at any point and nothing is saved '
                'until you build your map.',
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: onClose,
            child: const Text('Not right now'),
          ),
        ),
      ],
    );
  }
}

class IntakeLifeStageStep extends StatelessWidget {
  const IntakeLifeStageStep({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onContinue,
    required this.onBack,
  });

  final LifeStage? selected;
  final ValueChanged<LifeStage> onSelect;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IntakeStepHeader(
          eyebrow: 'Step 2 · Your season',
          title: 'Where are you\nright now?',
          subtitle:
              'This helps us choose the examples, language and small missions '
              'that fit your real life. There is no wrong answer.',
        ),
        const SizedBox(height: 22),
        for (final stage in LifeStage.values) ...[
          IntakeChoiceCard(
            title: stage.label,
            description: stage.description,
            icon: _stageIcon(stage),
            selected: selected == stage,
            onTap: () => onSelect(stage),
          ),
          if (stage != LifeStage.values.last) const SizedBox(height: 8),
        ],
        const SizedBox(height: 24),
        IntakeStepActions(
          label: 'Continue',
          onPressed: selected == null ? null : onContinue,
          onBack: onBack,
          note: const IntakeNote(
            text:
                'Your answer picks a starting track. You can change the track '
                'later without retaking the intake.',
          ),
        ),
      ],
    );
  }
}

class IntakeConcernStep extends StatelessWidget {
  const IntakeConcernStep({
    super.key,
    required this.concern,
    required this.duration,
    required this.onConcern,
    required this.onDuration,
    required this.onContinue,
    required this.onBack,
  });

  final Concern? concern;
  final DurationBand? duration;
  final ValueChanged<Concern> onConcern;
  final ValueChanged<DurationBand> onDuration;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ready = concern != null && duration != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IntakeStepHeader(
          eyebrow: 'Step 3 · What is heavy',
          title: 'What has been\nweighing on you?',
          subtitle:
              'Choose what feels closest, even if it is not a perfect fit. '
              'You can name more than one thing later.',
        ),
        const SizedBox(height: 22),
        const SectionLabel('What feels closest?'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in Concern.values)
              IntakePill(
                label: item.shortLabel,
                selected: concern == item,
                onTap: () => onConcern(item),
              ),
          ],
        ),
        if (concern != null) ...[
          const SizedBox(height: 12),
          IntakeNote(text: concern!.description),
        ],
        const SizedBox(height: 24),
        const SectionLabel('How long has it been there?'),
        const SizedBox(height: 10),
        for (final band in DurationBand.values) ...[
          IntakeChoiceCard(
            title: band.label,
            selected: duration == band,
            onTap: () => onDuration(band),
          ),
          if (band != DurationBand.values.last) const SizedBox(height: 8),
        ],
        const SizedBox(height: 24),
        IntakeStepActions(
          label: 'Continue',
          onPressed: ready ? onContinue : null,
          onBack: onBack,
        ),
      ],
    );
  }
}

class IntakeImpactStep extends StatelessWidget {
  const IntakeImpactStep({
    super.key,
    required this.impact,
    required this.goals,
    required this.onImpact,
    required this.onToggleGoal,
    required this.onContinue,
    required this.onBack,
  });

  static const goalOptions = [
    'Sleep better',
    'Feel calmer day to day',
    'Understand my patterns',
    'Set healthier boundaries',
    'Rebuild my routine',
    'Talk to someone I trust',
    'Make room for grief',
    'Feel more present with family',
    'Build a plan I can keep',
  ];

  final int impact;
  final Set<String> goals;
  final ValueChanged<int> onImpact;
  final ValueChanged<String> onToggleGoal;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IntakeStepHeader(
          eyebrow: 'Step 4 · The shape of it',
          title: 'How much is it\ntouching your days?',
          subtitle:
              'There is no score to get right. This helps us decide how small '
              'the first steps should be.',
        ),
        const SizedBox(height: 22),
        const SectionLabel('Right now, it affects me…'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var value = 1; value <= 5; value++)
              IntakePill(
                label: _impactLabel(value),
                selected: impact == value,
                onTap: () => onImpact(value),
              ),
          ],
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            const Expanded(child: SectionLabel('What would feel different?')),
            Text(
              '${goals.length} of 3 chosen',
              style: AppTheme.sans(10.5, color: AppColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Choose up to three. These become the aims on your Wellness Map.',
          style: AppTheme.sans(11.5, color: AppColors.body, height: 1.45),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final goal in goalOptions)
              IntakePill(
                label: goal,
                selected: goals.contains(goal),
                onTap: () => onToggleGoal(goal),
              ),
          ],
        ),
        const SizedBox(height: 24),
        IntakeStepActions(
          label: 'Continue',
          onPressed: goals.isEmpty ? null : onContinue,
          onBack: onBack,
          note: const IntakeNote(
            text:
                'You can leave goals blank later. For now, one aim gives the '
                'first week a direction.',
          ),
        ),
      ],
    );
  }
}

class IntakePreferencesStep extends StatelessWidget {
  const IntakePreferencesStep({
    super.key,
    required this.language,
    required this.faithLens,
    required this.timePerDay,
    required this.supportPreference,
    required this.onLanguage,
    required this.onFaithLens,
    required this.onTime,
    required this.onSupport,
    required this.onContinue,
    required this.onBack,
  });

  final LanguagePreference language;
  final FaithLens faithLens;
  final int timePerDay;
  final SupportPreference? supportPreference;
  final ValueChanged<LanguagePreference> onLanguage;
  final ValueChanged<FaithLens> onFaithLens;
  final ValueChanged<int> onTime;
  final ValueChanged<SupportPreference> onSupport;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IntakeStepHeader(
          eyebrow: 'Step 5 · How to hold it',
          title: 'How should we\nwalk with you?',
          subtitle:
              'Your culture, faith and available time are not side details. '
              'They shape what support feels like.',
        ),
        const SizedBox(height: 22),
        const SectionLabel('Language'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in LanguagePreference.values)
              IntakePill(
                label: item.label,
                selected: language == item,
                onTap: () => onLanguage(item),
              ),
          ],
        ),
        if (language == LanguagePreference.pidgin) ...[
          const SizedBox(height: 10),
          const IntakeNote(
            text:
                'This build is written in English. Your Pidgin preference is '
                'saved and will shape the next language build.',
          ),
        ],
        const SizedBox(height: 24),
        const SectionLabel('Faith lens'),
        const SizedBox(height: 10),
        for (final item in FaithLens.values) ...[
          IntakeChoiceCard(
            title: item.label,
            selected: faithLens == item,
            onTap: () => onFaithLens(item),
          ),
          if (item != FaithLens.values.last) const SizedBox(height: 8),
        ],
        const SizedBox(height: 24),
        const SectionLabel('Time you can give most days'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final minutes in const [5, 10, 15])
              IntakePill(
                label: minutes == 15 ? '15+ min' : '$minutes min',
                selected: timePerDay == minutes,
                onTap: () => onTime(minutes),
              ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionLabel('Support you would like'),
        const SizedBox(height: 10),
        for (final item in SupportPreference.values) ...[
          IntakeChoiceCard(
            title: item.label,
            description: _supportDescription(item),
            icon: _supportIcon(item),
            tag: item == SupportPreference.peers || item.isHuman
                ? 'Later build'
                : null,
            selected: supportPreference == item,
            onTap: () => onSupport(item),
          ),
          if (item != SupportPreference.values.last) const SizedBox(height: 8),
        ],
        if (supportPreference != null && (supportPreference!.isSocial)) ...[
          const SizedBox(height: 10),
          const IntakeNote(
            text:
                'Peer circles and human guides arrive in a later build. Your '
                'preference is saved, and the AI companion is available now.',
          ),
        ],
        const SizedBox(height: 24),
        IntakeStepActions(
          label: 'Continue',
          onPressed: supportPreference == null ? null : onContinue,
          onBack: onBack,
        ),
      ],
    );
  }
}

class IntakePhqStep extends StatelessWidget {
  const IntakePhqStep({
    super.key,
    required this.answers,
    required this.onAnswer,
    required this.onContinue,
    required this.onBack,
    required this.onOpenSupport,
  });

  static const questions = [
    'Little interest or pleasure in doing things',
    'Feeling down, hopeless or low',
    'Trouble falling or staying asleep, or sleeping too much',
    'Feeling tired or having little energy',
    'Poor appetite or overeating',
    'Feeling bad about yourself — or that you are a failure or have let '
        'yourself or your family down',
    'Trouble concentrating on things, such as reading, work or watching TV',
    'Moving or speaking so slowly that other people could have noticed — or '
        'the opposite, being so fidgety or restless that you have been moving '
        'around a lot more than usual',
    'Thoughts that you would be better off dead or of hurting yourself in '
        'some way',
  ];

  final List<int?> answers;
  final void Function(int index, int value) onAnswer;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final VoidCallback onOpenSupport;

  @override
  Widget build(BuildContext context) {
    final answered = answers.where((value) => value != null).length;
    final ready = answered == questions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IntakeStepHeader(
          eyebrow: 'Step 6 · How you have been',
          title: 'The last two\nweeks.',
          subtitle:
              'Over the last two weeks, how often have you been bothered by '
              'the following? These are standard wellbeing questions, not a '
              'diagnosis.',
        ),
        const SizedBox(height: 14),
        IntakeNote(
          text: answered == questions.length
              ? 'All ${questions.length} answered. You can change any answer.'
              : '$answered of ${questions.length} answered. Take your time.',
          icon: answered == questions.length
              ? Icons.check_circle_outline_rounded
              : Icons.edit_note_rounded,
        ),
        const SizedBox(height: 14),
        for (var index = 0; index < questions.length; index++) ...[
          ScaleQuestion(
            number: index + 1,
            question: questions[index],
            value: answers[index],
            onChanged: (value) => onAnswer(index, value),
            note: index == 8
                ? const SafetyNote(
                    text:
                        'If you are having thoughts of hurting yourself, '
                        'please reach a real person now. You deserve support, '
                        'not a score.',
                    icon: Icons.favorite_border_rounded,
                    color: AppColors.dangerSoft,
                    iconColor: AppColors.danger,
                  )
                : null,
            noteAction: index == 8
                ? TextButton.icon(
                    onPressed: onOpenSupport,
                    icon: const Icon(Icons.open_in_new_rounded, size: 14),
                    label: const Text('Open support now'),
                  )
                : null,
          ),
          if (index != questions.length - 1) const SizedBox(height: 9),
        ],
        const SizedBox(height: 23),
        IntakeStepActions(
          label: 'Continue',
          onPressed: ready ? onContinue : null,
          onBack: onBack,
          note: const IntakeNote(
            text:
                'You can stop here at any time. Nothing is saved until the '
                'end, and you can delete it from the You tab.',
          ),
        ),
      ],
    );
  }
}

class IntakeGadStep extends StatelessWidget {
  const IntakeGadStep({
    super.key,
    required this.answers,
    required this.onAnswer,
    required this.onContinue,
    required this.onBack,
    required this.onOpenSupport,
  });

  static const questions = [
    'Feeling nervous, anxious or on edge',
    'Not being able to stop or control worrying',
    'Worrying too much about different things',
    'Trouble relaxing',
    'Being so restless that it is hard to sit still',
    'Becoming easily annoyed or irritable',
    'Feeling afraid, as if something awful might happen',
  ];

  final List<int?> answers;
  final void Function(int index, int value) onAnswer;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final VoidCallback onOpenSupport;

  @override
  Widget build(BuildContext context) {
    final answered = answers.where((value) => value != null).length;
    final ready = answered == questions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IntakeStepHeader(
          eyebrow: 'Step 7 · Worry and tension',
          title: 'When the mind\nwill not settle.',
          subtitle:
              'Over the last two weeks, how often have you been bothered by '
              'the following? Answer for how it has actually been, not how '
              'you think it should be.',
        ),
        const SizedBox(height: 14),
        IntakeNote(
          text: answered == questions.length
              ? 'All ${questions.length} answered. You can change any answer.'
              : '$answered of ${questions.length} answered. Take your time.',
          icon: answered == questions.length
              ? Icons.check_circle_outline_rounded
              : Icons.edit_note_rounded,
        ),
        const SizedBox(height: 14),
        for (var index = 0; index < questions.length; index++) ...[
          ScaleQuestion(
            number: index + 1,
            question: questions[index],
            value: answers[index],
            onChanged: (value) => onAnswer(index, value),
          ),
          if (index != questions.length - 1) const SizedBox(height: 9),
        ],
        const SizedBox(height: 18),
        TextButton.icon(
          onPressed: onOpenSupport,
          icon: const Icon(Icons.favorite_border_rounded, size: 16),
          label: const Text('Talk to someone now'),
        ),
        const SizedBox(height: 5),
        IntakeStepActions(
          label: 'Continue to safety check',
          onPressed: ready ? onContinue : null,
          onBack: onBack,
        ),
      ],
    );
  }
}

class IntakeSafetyStep extends StatelessWidget {
  const IntakeSafetyStep({
    super.key,
    required this.safety,
    required this.crisisOpened,
    required this.onSelect,
    required this.onContinue,
    required this.onBack,
    required this.onOpenSupport,
  });

  final SafetyCheck? safety;
  final bool crisisOpened;
  final ValueChanged<SafetyCheck> onSelect;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final VoidCallback onOpenSupport;

  @override
  Widget build(BuildContext context) {
    final blocked = safety == null || safety == SafetyCheck.urgent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IntakeStepHeader(
          eyebrow: 'Step 8 · Safety first',
          title: 'Before the map,\none honest check.',
          subtitle:
              'This matters more than any score. Are you safe in this moment? '
              'You can change your answer later.',
        ),
        const SizedBox(height: 22),
        for (final item in SafetyCheck.values) ...[
          IntakeChoiceCard(
            title: item.label,
            description: item.description,
            icon: _safetyIcon(item),
            danger: item == SafetyCheck.urgent,
            selected: safety == item,
            onTap: () => onSelect(item),
          ),
          if (item != SafetyCheck.values.last) const SizedBox(height: 9),
        ],
        if (crisisOpened) ...[
          const SizedBox(height: 14),
          const IntakeNote(
            tone: IntakeNoteTone.danger,
            icon: Icons.favorite_border_rounded,
            text:
                'Support has been opened for you. You can stay there, or come '
                'back here when you feel ready. We will not rush you.',
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.claySoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.clay.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'If you are in immediate danger',
                style: AppTheme.sans(
                  12.5,
                  weight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Call 112 or go to the nearest emergency department. Ìwòsàn '
                'cannot send emergency services.',
                style: AppTheme.sans(11.5, color: AppColors.body, height: 1.45),
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: onOpenSupport,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: AppColors.clay,
                ),
                icon: const Icon(Icons.phone_in_talk_rounded, size: 15),
                label: const Text('See free support lines'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        IntakeStepActions(
          label: 'Review my answers',
          onPressed: blocked ? null : onContinue,
          onBack: onBack,
          note: safety == SafetyCheck.urgent
              ? const IntakeNote(
                  tone: IntakeNoteTone.danger,
                  text:
                      'Please reach a real person before continuing. The map '
                      'can wait; your safety cannot.',
                )
              : null,
        ),
      ],
    );
  }
}

class IntakeReviewStep extends StatelessWidget {
  const IntakeReviewStep({
    super.key,
    required this.intake,
    required this.onBuild,
    required this.onBack,
    required this.busy,
  });

  final IntakeRecord intake;
  final VoidCallback onBuild;
  final VoidCallback onBack;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final bandColor = switch (intake.riskBand) {
      RiskBand.green => AppColors.success,
      RiskBand.amber => AppColors.amber,
      RiskBand.red => AppColors.danger,
    };
    final bandBackground = switch (intake.riskBand) {
      RiskBand.green => AppColors.sageSoft,
      RiskBand.amber => AppColors.amberSoft,
      RiskBand.red => AppColors.dangerSoft,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IntakeStepHeader(
          eyebrow: 'Step 9 · Before the map',
          title: 'This is what\nwe heard.',
          subtitle:
              'Check that this feels true. You can go back and change any '
              'answer before we build your map.',
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppGradients.forest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _riskIcon(intake.riskBand),
                    size: 18,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'YOUR SUPPORT BAND',
                      style: AppTheme.sans(
                        9.5,
                        weight: FontWeight.w800,
                        color: AppColors.sageLight,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: bandBackground,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      intake.riskBand.label,
                      style: AppTheme.sans(
                        10.5,
                        weight: FontWeight.w800,
                        color: bandColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                intake.riskBand.weather,
                style: AppTheme.display(
                  29,
                  color: AppColors.paper,
                  height: 1.05,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                intake.riskBand.description,
                style: AppTheme.sans(
                  12.5,
                  color: AppColors.paper.withValues(alpha: 0.74),
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(17, 4, 17, 8),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              _ReviewRow(label: 'Your season', value: intake.lifeStage.label),
              _ReviewRow(label: 'What is heavy', value: intake.concern.label),
              _ReviewRow(label: 'How long', value: intake.duration.label),
              _ReviewRow(
                label: 'Touching your days',
                value: intake.impactLabel,
              ),
              _ReviewRow(
                label: 'What you want',
                value: intake.goals.join(' · '),
              ),
              _ReviewRow(
                label: 'Your rhythm',
                value:
                    '${intake.timeLabel} a day · ${intake.language.label} · '
                    '${intake.faithLens.label}',
              ),
              _ReviewRow(
                label: 'Support',
                value:
                    '${intake.supportPreference.label} · '
                    '${intake.recommendedTrack.shortLabel} track',
              ),
              _ReviewRow(
                label: 'Safety',
                value: intake.safetyCheck.label,
                last: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const IntakeNote(
          icon: Icons.lock_outline_rounded,
          text:
              'Your answers are stored only on this device in this demo. The '
              'raw check answers stay in your private data export — never in '
              'the map itself.',
        ),
        const SizedBox(height: 22),
        IntakeStepActions(
          label: 'Build my Wellness Map',
          icon: Icons.map_outlined,
          onPressed: onBuild,
          onBack: onBack,
          busy: busy,
        ),
      ],
    );
  }
}

class _IntroTag extends StatelessWidget {
  const _IntroTag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.paper.withValues(alpha: 0.10)),
      ),
      child: Text(
        label,
        style: AppTheme.sans(10, color: AppColors.sageLight, height: 1.2),
      ),
    );
  }
}

class _IntroPoint extends StatelessWidget {
  const _IntroPoint({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: AppColors.forest),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.sans(
                    13.5,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: AppTheme.sans(12, color: AppColors.body, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    required this.value,
    this.last = false,
  });

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label.toUpperCase(),
              style: AppTheme.sans(
                8.8,
                weight: FontWeight.w800,
                color: AppColors.muted,
                letterSpacing: 0.9,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: AppTheme.sans(
                12.5,
                weight: FontWeight.w600,
                color: AppColors.ink,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapRingPainter extends CustomPainter {
  const _MapRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.82, size.height * 0.8);
    for (var index = 0; index < 5; index++) {
      canvas.drawCircle(
        center,
        45.0 + index * 36,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.paper.withValues(alpha: 0.11 - index * 0.016),
      );
    }
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = AppColors.gold.withValues(alpha: 0.4);
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.78, size.height * 0.78),
        radius: math.min(size.width, size.height) * 0.28,
      ),
      math.pi * 1.15,
      math.pi * 0.55,
      false,
      arc,
    );
    canvas.drawCircle(
      Offset(size.width * 0.95, size.height * 0.22),
      4,
      Paint()..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _impactLabel(int value) => switch (value) {
  1 => 'A little',
  2 => 'Some',
  3 => 'Moderately',
  4 => 'Quite a lot',
  5 => 'A great deal',
  _ => 'Moderately',
};

IconData _stageIcon(LifeStage stage) => switch (stage) {
  LifeStage.student => Icons.school_outlined,
  LifeStage.professional => Icons.work_outline_rounded,
  LifeStage.parent => Icons.family_restroom_rounded,
  LifeStage.other => Icons.all_inclusive_rounded,
};

IconData _supportIcon(SupportPreference preference) => switch (preference) {
  SupportPreference.solo => Icons.self_improvement_rounded,
  SupportPreference.ai => Icons.chat_bubble_outline_rounded,
  SupportPreference.peers => Icons.groups_2_outlined,
  SupportPreference.human => Icons.support_agent_rounded,
  SupportPreference.notSure => Icons.explore_outlined,
};

String _supportDescription(SupportPreference preference) =>
    switch (preference) {
      SupportPreference.solo =>
        'Quiet practices and reflections, at your pace.',
      SupportPreference.ai =>
        'A boundaried, scripted companion for the in-between.',
      SupportPreference.peers =>
        'A small, moderated circle of people with similar weather.',
      SupportPreference.human => 'A trained Nigerian guide, when you want one.',
      SupportPreference.notSure => 'Keep the map open; decide as you go.',
    };

IconData _safetyIcon(SafetyCheck check) => switch (check) {
  SafetyCheck.safe => Icons.shield_outlined,
  SafetyCheck.shaky => Icons.people_outline_rounded,
  SafetyCheck.urgent => Icons.emergency_rounded,
};

IconData _riskIcon(RiskBand band) => switch (band) {
  RiskBand.green => Icons.wb_sunny_outlined,
  RiskBand.amber => Icons.cloud_outlined,
  RiskBand.red => Icons.thunderstorm_outlined,
};
