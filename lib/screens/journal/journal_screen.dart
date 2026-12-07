import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/daily_loop.dart';
import '../../models/journal_entry.dart';
import '../../state/app_scope.dart';
import '../../widgets/botanical_art.dart';
import '../../widgets/page.dart';
import '../../widgets/motion.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import '../../widgets/visual_motifs.dart';
import '../crisis/crisis_screen.dart';
import '../daily/check_in_screen.dart';

/// A private, local journal. The prompt adapts to today's check-in, but a
/// check-in is never required to write.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _composerKey = GlobalKey();

  String? _selectedPromptId;
  JournalEntry? _editing;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  int get _wordCount {
    final text = _controller.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  JournalPrompt _promptFor(DailyCheckIn? checkIn) {
    final selected = _selectedPromptId;
    if (selected != null) return journalPromptById(selected);
    return journalPromptForCheckIn(checkIn);
  }

  Future<void> _save(DailyCheckIn? checkIn) async {
    final body = _controller.text.trim();
    if (body.isEmpty) {
      _focusNode.requestFocus();
      return;
    }
    final state = AppScope.of(context);
    final now = DateTime.now();
    final prompt = _promptFor(checkIn);
    final existing = _editing;
    final entry = existing == null
        ? JournalEntry(
            id: newJournalEntryId(now),
            dayKey: dayKeyFor(now),
            promptId: prompt.id,
            promptTitle: prompt.title,
            promptQuestion: prompt.question,
            body: body,
            createdAt: now,
            updatedAt: now,
          )
        : existing.copyWith(
            promptId: prompt.id,
            promptTitle: prompt.title,
            promptQuestion: prompt.question,
            body: body,
            updatedAt: now,
          );

    setState(() => _busy = true);
    await state.saveJournalEntry(entry);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _editing = null;
      _selectedPromptId = null;
      _controller.clear();
      _focusNode.unfocus();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(existing == null ? 'Note saved.' : 'Note updated.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _edit(JournalEntry entry) {
    setState(() {
      _editing = entry;
      _selectedPromptId = entry.promptId;
      _controller.text = entry.body;
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    });
    final context = _composerKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: AppMotion.of(context, AppMotion.page),
        curve: AppMotion.ease,
        alignment: 0.05,
      );
    }
    _focusNode.requestFocus();
  }

  void _cancelEdit() {
    setState(() {
      _editing = null;
      _selectedPromptId = null;
      _controller.clear();
      _focusNode.unfocus();
    });
  }

  Future<void> _delete(JournalEntry entry) async {
    final state = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.paper,
        title: const Text('Delete this note?'),
        content: const Text(
          'This note will be removed from this device. It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete note'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await state.deleteJournalEntry(entry.id);
    if (!mounted) return;
    if (_editing?.id == entry.id) {
      setState(() {
        _editing = null;
        _selectedPromptId = null;
        _controller.clear();
      });
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Note deleted.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openCheckIn() async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const CheckInScreen()));
    if (mounted) setState(() {});
  }

  Future<void> _openSupport() async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const CrisisScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final todayKey = dayKeyFor(DateTime.now());
    final checkIn = state.checkInForDay(todayKey);
    final entries = state.journalEntries;
    final prompt = _promptFor(checkIn);

    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 520;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  const PageHeader(
                    eyebrow: 'Progress & reflection',
                    title: 'Journal',
                    subtitle:
                        'Private by design. Yours to keep, export, or delete.',
                  ),
                  Positioned(
                    top: compact ? -2 : -8,
                    right: compact ? -2 : -4,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.72,
                        child: JournalCorner(width: compact ? 70 : 108),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 26),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 860;
              final composer = FadeSlideIn(
                delay: AppMotion.stagger(1),
                child: _buildComposer(checkIn: checkIn, prompt: prompt),
              );
              final notes = FadeSlideIn(
                delay: AppMotion.stagger(2),
                child: _buildNotes(entries),
              );
              if (!wide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [composer, const SizedBox(height: 26), notes],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: composer),
                  const SizedBox(width: 22),
                  Expanded(flex: 5, child: notes),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const SafetyNote(
            text:
                'This build keeps journal text on this device. It is never '
                'sent to the companion or scanned, and is included in export '
                'and delete-all.',
            icon: Icons.lock_outline_rounded,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _openSupport,
              icon: const Icon(Icons.support_outlined, size: 17),
              label: const Text('Need support now?'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.clay,
                textStyle: AppTheme.sans(12, weight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer({
    required DailyCheckIn? checkIn,
    required JournalPrompt prompt,
  }) {
    final canSave = _controller.text.trim().isNotEmpty && !_busy;
    return SoftCard(
      key: _composerKey,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SectionLabel(
                _editing == null ? 'Today’s prompt' : 'Editing a note',
              ),
              const Icon(
                Icons.lock_outline_rounded,
                size: 14,
                color: AppColors.muted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSize(
            duration: AppMotion.of(context, AppMotion.standard),
            alignment: Alignment.topLeft,
            curve: AppMotion.ease,
            child: AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.standard),
              switchInCurve: AppMotion.ease,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topLeft,
                children: [for (final child in previous) child, ?current],
              ),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.025),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                prompt.question,
                key: ValueKey(prompt.id),
                style: AppTheme.display(24, height: 1.12, letterSpacing: -0.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (checkIn != null) ...[
                Tag(
                  text: 'Check-in: ${shortMoodLabel(checkIn.mood)}',
                  color: checkIn.isLow ? AppColors.clay : AppColors.forest,
                  background: checkIn.isLow
                      ? AppColors.claySoft
                      : AppColors.sageSoft,
                ),
                Tag(
                  text: checkIn.trigger.shortLabel,
                  color: AppColors.body,
                  background: AppColors.cream,
                ),
              ] else
                const Tag(
                  text: 'No check-in yet',
                  color: AppColors.muted,
                  background: AppColors.cream,
                ),
              const Tag(
                text: 'Optional',
                color: AppColors.forest,
                background: AppColors.sageSoft,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'No one else sees this. A sentence, a list, or one messy line is '
            'enough.',
            style: AppTheme.sans(12.5, color: AppColors.body, height: 1.5),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final choice in journalPromptChoices(checkIn))
                _PromptChip(
                  label: choice.title,
                  selected: choice.id == prompt.id,
                  onTap: () {
                    setState(() => _selectedPromptId = choice.id);
                    _focusNode.requestFocus();
                  },
                ),
            ],
          ),
          if (checkIn == null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _openCheckIn,
                icon: const Icon(Icons.check_circle_outline_rounded, size: 17),
                label: const Text('Add today’s check-in (optional)'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            key: const Key('journal-input'),
            controller: _controller,
            focusNode: _focusNode,
            minLines: 5,
            maxLines: 10,
            maxLength: 2000,
            style: AppTheme.sans(14, color: AppColors.ink, height: 1.55),
            decoration: InputDecoration(
              hintText: 'Start anywhere. This page is yours.',
              hintStyle: AppTheme.sans(13, color: AppColors.muted),
              counterText: '',
              filled: true,
              fillColor: AppColors.cream,
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.sage, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$_wordCount ${_wordCount == 1 ? 'word' : 'words'} · local only',
                style: AppTheme.sans(10.5, color: AppColors.muted),
              ),
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_editing != null)
                    TextButton(
                      onPressed: _busy ? null : _cancelEdit,
                      child: const Text('Cancel'),
                    ),
                  FilledButton.icon(
                    onPressed: canSave ? () => _save(checkIn) : null,
                    icon: _busy
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.paper,
                            ),
                          )
                        : const Icon(Icons.edit_note_rounded, size: 18),
                    label: Text(
                      _editing == null ? 'Save note' : 'Save changes',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      textStyle: AppTheme.sans(12.5, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotes(List<JournalEntry> entries) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const SectionLabel('Your notes'),
            Text(
              entries.isEmpty ? 'Empty is okay' : '${entries.length} saved',
              style: AppTheme.sans(11, color: AppColors.muted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          SoftCard(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 330;
                final art = BotanicalArt(
                  scene: BotanicalScene.journal,
                  width: compact ? 88 : 116,
                  animate: true,
                );
                final copy = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nothing here yet.',
                      style: AppTheme.sans(
                        14,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'You don’t have to write today. If you do, one honest '
                      'line is enough.',
                      style: AppTheme.sans(
                        12,
                        color: AppColors.body,
                        height: 1.5,
                      ),
                    ),
                  ],
                );
                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [art, const SizedBox(height: 8), copy],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: copy),
                    const SizedBox(width: 14),
                    art,
                  ],
                );
              },
            ),
          )
        else
          for (var index = 0; index < entries.length; index++) ...[
            FadeSlideIn(
              key: ValueKey(entries[index].id),
              child: _NoteCard(
                entry: entries[index],
                onEdit: () => _edit(entries[index]),
                onDelete: () => _delete(entries[index]),
              ),
            ),
            if (index != entries.length - 1) const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedScale(
        scale: selected ? 1.015 : 1,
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
                  horizontal: 11,
                  vertical: 7,
                ),
                child: Text(
                  label,
                  style: AppTheme.sans(
                    10.5,
                    weight: FontWeight.w700,
                    color: selected ? AppColors.paper : AppColors.body,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final JournalEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final time =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:'
        '${entry.createdAt.minute.toString().padLeft(2, '0')}';
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                entry.promptTitle,
                style: AppTheme.sans(
                  10.5,
                  weight: FontWeight.w800,
                  color: AppColors.clay,
                  letterSpacing: 1.1,
                ),
              ),
              Text(
                '${entry.createdAt.day}/${entry.createdAt.month}/'
                '${entry.createdAt.year} · $time',
                style: AppTheme.sans(10, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            entry.bodyText,
            maxLines: 7,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.sans(13, color: AppColors.body, height: 1.55),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: onEdit,
                tooltip: 'Edit note',
                icon: const Icon(Icons.edit_outlined, size: 17),
                color: AppColors.forest,
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete note',
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                color: AppColors.danger,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
