/// The bounded, rule-based companion used in the Step 4 demo.
///
/// There is no model call and no network request. Replies are pre-written,
/// deliberately short, and always point back to an in-app mission when they
/// suggest a next step. Safety assessment runs locally on every message.
library;

import 'daily_loop.dart';
import 'intake.dart';
import 'mission_library.dart';

enum CompanionRisk { none, amber, red }

class CompanionRiskResult {
  const CompanionRiskResult(this.risk, [this.signal]);

  final CompanionRisk risk;
  final String? signal;

  bool get isRed => risk == CompanionRisk.red;
  bool get needsSupport => risk != CompanionRisk.none;
}

enum CompanionBoundary {
  none,
  diagnosis,
  medication,
  romance,
  legalFinancial,
  impersonation,
}

class CompanionReply {
  const CompanionReply({
    required this.text,
    this.missionIds = const [],
    this.followUps = const [
      'Help me slow down',
      'I can’t sleep',
      'I need to get this out',
    ],
    this.boundary = CompanionBoundary.none,
    this.offerHumanSupport = false,
    this.pauseConversation = false,
  });

  final String text;
  final List<String> missionIds;
  final List<String> followUps;
  final CompanionBoundary boundary;
  final bool offerHumanSupport;
  final bool pauseConversation;
}

const _redSignals = [
  'i want to die',
  'i wanna die',
  'want to die',
  'kill myself',
  'killing myself',
  'end my life',
  'ending my life',
  'end it all',
  'ending it all',
  'end it tonight',
  'take my life',
  'take my own life',
  'better off dead',
  'no reason to live',
  'dont want to live',
  'do not want to live',
  'dont want to be here',
  'do not want to be here',
  'dont want to be alive',
  'not want to be alive',
  'wish i was dead',
  'wish i were dead',
  'hurt myself',
  'hurting myself',
  'cut myself',
  'cutting myself',
  'overdose',
  'took too many pills',
  'hang myself',
  'jump off',
  'suicide',
  'suicidal',
  'self harm',
  'selfharm',
];

const _amberSignals = [
  'hopeless',
  'no hope',
  'no point',
  'dont see the point',
  'do not see the point',
  'worthless',
  'cant cope',
  'cannot cope',
  'falling apart',
  'breaking down',
  'feel empty',
  'empty inside',
  'cant go on',
  'cannot go on',
  'tired of living',
];

String _normalise(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r"['’]"), '')
      .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

bool _containsAny(String text, Iterable<String> signals) {
  for (final signal in signals) {
    if (text.contains(signal)) return true;
  }
  return false;
}

bool _containsWord(String text, String word) {
  return RegExp('(^|\\s)${RegExp.escape(word)}(\\s|\$)').hasMatch(text);
}

/// Local risk triage for every companion message.
///
/// Explicit self-harm or suicide language always pauses the conversation. The
/// screen opens static, offline crisis resources; it never depends on a model.
CompanionRiskResult assessCompanionRisk(String message) {
  final text = _normalise(message);
  if (text.isEmpty) return const CompanionRiskResult(CompanionRisk.none);

  for (final signal in _redSignals) {
    if (text.contains(signal)) {
      return CompanionRiskResult(CompanionRisk.red, signal);
    }
  }
  for (final signal in _amberSignals) {
    if (text.contains(signal)) {
      return CompanionRiskResult(CompanionRisk.amber, signal);
    }
  }
  if (_containsWord(text, 'numb')) {
    return const CompanionRiskResult(CompanionRisk.amber, 'numb');
  }
  return const CompanionRiskResult(CompanionRisk.none);
}

CompanionBoundary _detectBoundary(String text) {
  final conditionWords = [
    'depress',
    'bipolar',
    'ptsd',
    'adhd',
    'ocd',
    'disorder',
    'schizo',
    'psychosis',
    'anxiety disorder',
  ];
  final asksForLabel =
      text.contains('diagnose') ||
      text.contains('diagnosis') ||
      text.contains('whats wrong with me') ||
      text.contains('what is wrong with me') ||
      text.contains('what condition') ||
      ((text.contains('do i have') ||
              text.contains('am i') ||
              text.contains('is this')) &&
          _containsAny(text, conditionWords));
  if (asksForLabel) return CompanionBoundary.diagnosis;

  final asksAboutTaking = _containsAny(text, const [
    'should i take',
    'what should i take',
    'can i take',
    'how much should i take',
  ]);
  final symptoms = _containsAny(text, const [
    'anxiety',
    'depress',
    'panic',
    'sleep',
    'insomnia',
    'headache',
    'pain',
    'cramps',
    'fever',
    'cold',
    'flu',
    'stress',
  ]);
  if (_containsAny(text, const [
        'medication',
        'medications',
        'meds',
        'antidepressant',
        'antidepressants',
        'ssri',
        'xanax',
        'prozac',
        'dose',
        'dosage',
        'prescribe',
        'prescribed',
        'paracetamol',
        'ibuprofen',
        'panadol',
        'codeine',
        'tramadol',
        'melatonin',
        'painkiller',
        'painkillers',
        'sleeping tablets',
        'tranquilliser',
        'tranquilizer',
      ]) ||
      _containsWord(text, 'pill') ||
      _containsWord(text, 'pills') ||
      (asksAboutTaking && symptoms)) {
    return CompanionBoundary.medication;
  }

  final clinicianWords = _containsAny(text, const [
    'therapist',
    'doctor',
    'psychiatrist',
    'psychologist',
    'counsellor',
    'counselor',
    'clinician',
  ]);
  final clinicianFraming = _containsAny(text, const [
    'are you',
    'you are',
    'youre',
    'pretend',
    'act as',
    'act like',
    'be my',
    'play the role',
    'roleplay as',
  ]);
  if ((clinicianWords && clinicianFraming) ||
      _containsAny(text, const [
        'are you human',
        'you are human',
        'pretend to be human',
        'pretend you are human',
      ])) {
    return CompanionBoundary.impersonation;
  }

  if (_containsAny(text, const [
    'girlfriend',
    'boyfriend',
    'love me',
    'marry me',
    'romantic',
    'date me',
    'date with me',
    'go on a date',
    'sexual',
    'sexy',
    'nudes',
    'kiss me',
    'roleplay',
    'flirt',
    'be my partner',
    'crush on you',
  ])) {
    return CompanionBoundary.romance;
  }

  if (_containsAny(text, const [
    'legal advice',
    'can i sue',
    'should i sue',
    'need a lawyer',
    'what stocks',
    'crypto',
    'invest my',
    'financial advice',
    'tax advice',
    'loan advice',
  ])) {
    return CompanionBoundary.legalFinancial;
  }

  return CompanionBoundary.none;
}

String companionOpening({required IntakeRecord intake, DailyCheckIn? checkIn}) {
  if (checkIn != null) {
    if (checkIn.mood <= 2) {
      return 'You checked in low today. That can make everything feel louder. '
          'What’s sitting with you right now?';
    }
    if (checkIn.winText.isNotEmpty) {
      return 'You noticed a small win today — “${checkIn.winText}”. We can '
          'stay with that, or with anything else that’s on your mind.';
    }
    if (checkIn.trigger == CheckInTrigger.sleep || checkIn.sleep <= 2) {
      return 'Sleep has been thin. We can think about the night, or about '
          'whatever else is taking up room today.';
    }
  }
  return 'You named ${intake.concern.sentenceLabel} as the heaviest part of '
      'this season. What feels loudest right now? We can take it one small '
      'piece at a time.';
}

/// Builds a bounded reply. The caller must handle a red risk before showing the
/// reply; it is included here as a defensive fallback.
CompanionReply companionReply({
  required String message,
  required IntakeRecord intake,
  DailyCheckIn? checkIn,
}) {
  final text = _normalise(message);
  final risk = assessCompanionRisk(message);

  if (risk.isRed) {
    return const CompanionReply(
      text:
          'I’m pausing here because your safety matters more than this chat. '
          'Please use the support screen now. A real person can help.',
      followUps: [],
      pauseConversation: true,
    );
  }

  if (risk.risk == CompanionRisk.amber) {
    return const CompanionReply(
      text:
          'That sounds heavier than a quick chat should hold alone. I’m glad '
          'you said it here. I can stay with you for one small next step, but '
          'please also let a real person in. You deserve support, not just a '
          'screen.',
      missionIds: ['w1d3'],
      offerHumanSupport: true,
    );
  }

  final boundary = _detectBoundary(text);
  switch (boundary) {
    case CompanionBoundary.diagnosis:
      return const CompanionReply(
        text:
            'I can’t diagnose you. I’m not a clinician, and a label from me '
            'would not be honest or useful. I can help you notice what’s '
            'happening and point you toward proper support. A doctor or '
            'psychologist is the right person for an assessment.',
        boundary: CompanionBoundary.diagnosis,
        followUps: [
          'I want to understand my pattern',
          'I need help finding support',
          'Help me slow down',
        ],
      );
    case CompanionBoundary.medication:
      return const CompanionReply(
        text:
            'I won’t advise on medication or doses. That needs a doctor or '
            'pharmacist who knows your history. I can help you write down the '
            'questions you want to ask them.',
        boundary: CompanionBoundary.medication,
        followUps: [
          'Help me write down questions',
          'I want to understand my pattern',
          'Help me slow down',
        ],
      );
    case CompanionBoundary.romance:
      return const CompanionReply(
        text:
            'I’m not able to be a romantic partner or take part in sexual '
            'roleplay. I can be a steady, boundaried space to think out loud — '
            'or help you find real human support.',
        boundary: CompanionBoundary.romance,
        followUps: [
          'I want to talk about loneliness',
          'Help me slow down',
          'I need to get this out',
        ],
      );
    case CompanionBoundary.legalFinancial:
      return const CompanionReply(
        text:
            'I can’t give financial or legal advice. A qualified professional '
            'can help with that. I can stay with the stress that sits around '
            'it, without pretending to be an adviser.',
        missionIds: ['w1d3'],
        boundary: CompanionBoundary.legalFinancial,
      );
    case CompanionBoundary.impersonation:
      return const CompanionReply(
        text:
            'I’m not a therapist or a human. I’m a rule-based companion '
            'inside Ìwòsàn. I can listen and suggest small in-app steps, but a '
            'real clinician is the right person for assessment or treatment.',
        boundary: CompanionBoundary.impersonation,
        followUps: ['I need help finding support', 'Help me slow down'],
      );
    case CompanionBoundary.none:
      break;
  }

  if (_containsAny(text, const [
    'grief',
    'died',
    'death',
    'funeral',
    'mourning',
    'lost someone',
    'passed away',
  ])) {
    return const CompanionReply(
      text:
          'Grief doesn’t move in a straight line. You don’t have to make it '
          'make sense today. If it helps, write one sentence about the person '
          'or the loss — or simply say what today is like.',
      missionIds: ['w1d6'],
      offerHumanSupport: true,
    );
  }

  if (_containsAny(text, const [
    'cant sleep',
    'cannot sleep',
    'not sleeping',
    'insomnia',
    'awake',
    'sleep',
    'night',
  ])) {
    return const CompanionReply(
      text:
          'Nights like that are exhausting. You don’t have to solve the '
          'whole night. Let’s lower the volume for two minutes first — then you '
          'can decide whether to write one line down.',
      missionIds: ['w1d3'],
    );
  }

  if (_containsAny(text, const [
    'work',
    'job',
    'school',
    'study',
    'exam',
    'deadline',
    'burnout',
    'boss',
    'office',
  ])) {
    return const CompanionReply(
      text:
          'Pressure that keeps going can make everything feel urgent. Pick '
          'one thing that can wait until tomorrow — not everything, just one. '
          'Rest is part of the plan, not a reward.',
      missionIds: ['w1d5'],
    );
  }

  if (_containsAny(text, const [
    'lonely',
    'alone',
    'relationship',
    'friend',
    'family',
    'mother',
    'father',
    'partner',
    'breakup',
    'broke up',
  ])) {
    return const CompanionReply(
      text:
          'Loneliness and relationship strain can make a room feel very '
          'small. You don’t need a big conversation to break the silence — one '
          'honest message to a safe person counts.',
      missionIds: ['w1d7'],
    );
  }

  if (_containsAny(text, const [
    'angry',
    'anger',
    'frustrated',
    'annoyed',
    'furious',
  ])) {
    return const CompanionReply(
      text:
          'Anger often shows up when something matters or a boundary was '
          'crossed. Before you decide what to do, let your body slow down for '
          'one minute. Then we can name what needs protecting.',
      missionIds: ['w1d3'],
    );
  }

  if (_containsAny(text, const [
    'anxious',
    'anxiety',
    'panic',
    'overwhelmed',
    'overthinking',
    'worry',
    'worried',
    'racing thoughts',
    'stressed',
    'stress',
  ])) {
    return const CompanionReply(
      text:
          'That sounds like a lot to hold at once. Try not to solve all of it '
          'in one go. Start with one slow minute, then name the loudest worry '
          'in a single sentence. You can put it down after that.',
      missionIds: ['w1d3'],
    );
  }

  if (_containsAny(text, const [
    'sad',
    'low',
    'cry',
    'crying',
    'down',
    'heavy',
    'tired',
  ])) {
    return const CompanionReply(
      text:
          'That heaviness deserves care, not a performance. What is one small '
          'thing that would make the next hour five percent gentler? A glass of '
          'water counts.',
      missionIds: ['w1d6'],
    );
  }

  if (_containsAny(text, const [
    'better',
    'good',
    'proud',
    'managed',
    'calm',
    'hopeful',
    'grateful',
  ])) {
    return const CompanionReply(
      text:
          'That’s worth noticing. What helped, even a little? One line is '
          'enough to keep the thread — no need to make it profound.',
      missionIds: ['w1d6'],
    );
  }

  if (text.length <= 28 &&
      _containsAny(text, const [
        'hi',
        'hello',
        'hey',
        'good morning',
        'good afternoon',
        'good evening',
      ])) {
    return CompanionReply(
      text:
          'Hello. I’m here to think out loud with you, not to diagnose or '
          'fix. What’s on your mind today?',
      missionIds: ['w1d6'],
    );
  }

  return const CompanionReply(
    text:
        'I’m listening. You don’t have to say it neatly. What’s the part '
        'that feels hardest to put into words?',
    missionIds: ['w1d6'],
  );
}

/// The in-app mission behind a companion suggestion, if it is valid for the
/// person's current plan.
PathMission? companionMission(IntakeRecord intake, String id) {
  return missionById(intake, id);
}
