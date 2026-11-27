/// Private journal models and prompts.
///
/// Journal text is deliberately kept out of the companion and never leaves the
/// device in this demo. Prompts are optional: a person can always write without
/// choosing one.
library;

import 'daily_loop.dart';

class JournalPrompt {
  const JournalPrompt({
    required this.id,
    required this.title,
    required this.question,
  });

  final String id;
  final String title;
  final String question;
}

const List<JournalPrompt> journalPrompts = [
  JournalPrompt(
    id: 'carrying',
    title: 'What you’re carrying',
    question: 'What’s one thing you’re carrying today?',
  ),
  JournalPrompt(
    id: 'small-win',
    title: 'One small win',
    question: 'What went even slightly better than expected?',
  ),
  JournalPrompt(
    id: 'drained',
    title: 'What drained me',
    question: 'What took more out of you than it should have?',
  ),
  JournalPrompt(
    id: 'need',
    title: 'One thing I need',
    question: 'Rest, help, space, honesty — what do you need?',
  ),
  JournalPrompt(
    id: 'kindness',
    title: 'A small kindness',
    question: 'What would feel gentle today, not productive?',
  ),
  JournalPrompt(
    id: 'sleep',
    title: 'The mind at night',
    question: 'What was your mind holding on to last night?',
  ),
];

JournalPrompt journalPromptById(String id) {
  for (final prompt in journalPrompts) {
    if (prompt.id == id) return prompt;
  }
  return journalPrompts.first;
}

/// The prompt that best fits the check-in, without making it feel clinical.
JournalPrompt journalPromptForCheckIn(DailyCheckIn? checkIn) {
  if (checkIn == null) return journalPromptById('carrying');
  if (checkIn.trigger == CheckInTrigger.sleep || checkIn.sleep <= 2) {
    return journalPromptById('sleep');
  }
  if (checkIn.mood <= 2) return journalPromptById('kindness');
  if (checkIn.winText.isNotEmpty) return journalPromptById('small-win');
  if (checkIn.trigger == CheckInTrigger.workStudy) {
    return journalPromptById('drained');
  }
  return journalPromptById('carrying');
}

/// The contextual prompt first, followed by the rest of the optional set.
List<JournalPrompt> journalPromptChoices(DailyCheckIn? checkIn) {
  final primary = journalPromptForCheckIn(checkIn);
  return [
    primary,
    ...journalPrompts.where((prompt) => prompt.id != primary.id),
  ];
}

String newJournalEntryId([DateTime? at]) {
  return 'note-${(at ?? DateTime.now()).microsecondsSinceEpoch}';
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.dayKey,
    required this.promptId,
    required this.promptTitle,
    required this.promptQuestion,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String dayKey;
  final String promptId;
  final String promptTitle;
  final String promptQuestion;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get bodyText => body.trim();

  JournalEntry copyWith({
    String? promptId,
    String? promptTitle,
    String? promptQuestion,
    String? body,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      id: id,
      dayKey: dayKey,
      promptId: promptId ?? this.promptId,
      promptTitle: promptTitle ?? this.promptTitle,
      promptQuestion: promptQuestion ?? this.promptQuestion,
      body: body ?? this.body,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'dayKey': dayKey,
    'promptId': promptId,
    'promptTitle': promptTitle,
    'promptQuestion': promptQuestion,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    final prompt = journalPromptById(json['promptId'] as String? ?? '');
    final created =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now();
    return JournalEntry(
      id: json['id'] as String? ?? 'note-${created.microsecondsSinceEpoch}',
      dayKey: json['dayKey'] as String? ?? dayKeyFor(created),
      promptId: prompt.id,
      promptTitle: json['promptTitle'] as String? ?? prompt.title,
      promptQuestion: json['promptQuestion'] as String? ?? prompt.question,
      body: json['body'] as String? ?? '',
      createdAt: created,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? created,
    );
  }
}
