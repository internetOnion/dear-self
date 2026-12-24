import 'package:dear_self/models/entry.dart';
import 'package:dear_self/ui/entry/mood/mood_card.dart';
import 'package:flutter/material.dart';

class MoodIcon extends StatelessWidget {
  final Mood mood;
  final double size;
  final VoidCallback? onPressed;

  const MoodIcon({
    super.key,
    required this.mood,
    this.size = 40,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Image.asset(
      mood.assetPath,
      width: size,
      height: size,
      semanticLabel: mood.label,
    );
    if (onPressed == null) {
      return icon;
    }
    return IconButton(onPressed: onPressed, icon: icon);
  }
}
