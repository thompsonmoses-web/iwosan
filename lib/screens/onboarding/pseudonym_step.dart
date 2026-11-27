import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';

class PseudonymStep extends StatefulWidget {
  const PseudonymStep({
    super.key,
    required this.initialValue,
    required this.onContinue,
  });

  final String initialValue;
  final ValueChanged<String> onContinue;

  @override
  State<PseudonymStep> createState() => _PseudonymStepState();
}

class _PseudonymStepState extends State<PseudonymStep> {
  static const _suggestions = [
    'Still Water',
    'Lagos Dawn',
    'Amber',
    'Kola',
    'Quiet Fire',
    'Tomi',
  ];

  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _value => _controller.text.trim();
  bool get _valid => _value.isNotEmpty;

  void _choose(String suggestion) {
    _controller
      ..text = suggestion
      ..selection = TextSelection.collapsed(offset: suggestion.length);
    _focusNode.unfocus();
  }

  void _submit() {
    if (_valid) widget.onContinue(_value);
  }

  @override
  Widget build(BuildContext context) {
    final initial = _value.isEmpty ? '?' : _value.substring(0, 1).toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Your name here'),
        const SizedBox(height: 14),
        Text(
          'What should\nwe call you?',
          style: AppTheme.display(42, height: 1.02, letterSpacing: -1.2),
        ),
        const SizedBox(height: 16),
        Text(
          'A pseudonym is enough. It’s the only name anyone sees — including '
          'a future guide or circle. Choose something that feels like you, '
          'not your legal name.',
          style: AppTheme.sans(15, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.standard),
              curve: AppMotion.ease,
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _valid ? AppColors.forest : AppColors.sageSoft,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Text(
                initial,
                style: AppTheme.display(
                  24,
                  color: _valid ? AppColors.paper : AppColors.muted,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This is how you’ll appear',
                    style: AppTheme.sans(
                      11,
                      weight: FontWeight.w700,
                      color: AppColors.muted,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _valid ? _value : 'Choose a pseudonym below',
                    style: AppTheme.sans(
                      15,
                      weight: FontWeight.w700,
                      color: _valid ? AppColors.ink : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          maxLength: 24,
          onSubmitted: (_) => _submit(),
          buildCounter: (
            context, {
            required currentLength,
            required isFocused,
            required maxLength,
          }) => null,
          decoration: const InputDecoration(
            hintText: 'e.g. Still Water',
            prefixIcon: Icon(Icons.edit_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Try a name from nature, a place, or something only you understand.',
          style: AppTheme.sans(12, color: AppColors.muted, height: 1.45),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final suggestion in _suggestions)
              _SuggestionChip(
                label: suggestion,
                selected: _value == suggestion,
                onTap: () => _choose(suggestion),
              ),
          ],
        ),
        const SizedBox(height: 26),
        GradientButton(label: 'Continue', onPressed: _valid ? _submit : null),
        const SizedBox(height: 16),
        const SafetyNote(
          text: 'We never ask for your real name. You can change this later.',
          icon: Icons.visibility_off_outlined,
        ),
      ],
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.forestSoft : AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(99),
        side: BorderSide(color: selected ? AppColors.forest : AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Text(
            label,
            style: AppTheme.sans(
              12,
              weight: FontWeight.w600,
              color: selected ? AppColors.forest : AppColors.body,
            ),
          ),
        ),
      ),
    );
  }
}
