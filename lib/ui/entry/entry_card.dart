import 'package:dear_self/models/entry.dart';
import 'package:dear_self/ui/entry/mood/mood_card.dart';
import 'package:flutter/material.dart';

class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.date,
    required this.mood,
    required this.children,
  });

  final DateTime date;
  final Mood mood;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _EntryDate(date),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Image.asset(
                  mood.assetPath,
                  width: 96,
                  height: 96,
                  semanticLabel: mood.label,
                ),
              ),
              const Spacer(),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}

class _EntryDate extends StatelessWidget {
  const _EntryDate(this.date);

  final DateTime date;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return IntrinsicWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${_weekdays[date.weekday - 1]}.',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          Divider(
            height: 8,
            thickness: 1.5,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          Text(
            '${date.month}.${date.day}',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
