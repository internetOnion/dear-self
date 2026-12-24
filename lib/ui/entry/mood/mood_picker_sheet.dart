import 'package:dear_self/models/entry.dart';
import 'package:dear_self/ui/widgets/mood_icon.dart';
import 'package:flutter/material.dart';

Future<Mood?> showMoodPicker(BuildContext context, {required Mood selected}) =>
    showModalBottomSheet<Mood>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _MoodPickerSheet(selected: selected),
    );

class _MoodPickerSheet extends StatelessWidget {
  const _MoodPickerSheet({required this.selected});

  final Mood selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              'How did you feel?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final mood in Mood.values)
                  Expanded(
                    child: _MoodOption(
                      mood: mood,
                      isSelected: mood == selected,
                      onTap: () => Navigator.pop(context, mood),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodOption extends StatelessWidget {
  const _MoodOption({
    required this.mood,
    required this.isSelected,
    required this.onTap,
  });

  final Mood mood;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.onSurface
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            spacing: 4,
            children: [
              // The label below already names the mood for screen readers.
              ExcludeSemantics(child: MoodIcon(mood: mood, size: 48)),
              Text(mood.label),
            ],
          ),
        ),
      ),
    );
  }
}
