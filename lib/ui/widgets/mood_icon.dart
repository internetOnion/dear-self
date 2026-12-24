import 'package:dear_self/models/entry.dart';
import 'package:flutter/material.dart';

class MoodIcon extends StatelessWidget {
  final Mood mood;
  final double size;
  final VoidCallback? onPressed;

  const MoodIcon({
    super.key,
    required this.mood,
    this.size = 32,
    this.onPressed,
  });

  IconData _getIcon() {
    if (mood == Mood.awful) return Icons.sentiment_very_dissatisfied;
    if (mood == Mood.low) return Icons.sentiment_dissatisfied;
    if (mood == Mood.okay) return Icons.sentiment_neutral;
    if (mood == Mood.good) return Icons.sentiment_satisfied;
    return Icons.sentiment_very_satisfied;
  }

  @override
  Widget build(BuildContext context) {
    final icon = Icon(_getIcon(), color: Colors.black, size: size);
    if (onPressed == null) {
      return icon;
    }
    return IconButton(onPressed: onPressed, icon: icon);
  }
}
