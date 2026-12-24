import 'package:dear_self/models/entry.dart';
import 'package:flutter/material.dart';

extension MoodDisplay on Mood {
  String get assetPath => 'assets/moods/$name.png';
  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}

class MoodIcon extends StatelessWidget {
  const MoodIcon({super.key, required this.mood, this.size = 40});

  final Mood mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      mood.assetPath,
      width: size,
      height: size,
      semanticLabel: mood.label,
    );
  }
}
