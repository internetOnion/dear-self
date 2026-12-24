import 'package:dear_self/models/entry.dart';
import 'package:flutter/material.dart';

extension MoodDisplay on Mood {
  String get assetPath => 'assets/moods/$name.png';
  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}

class MoodCard extends StatelessWidget {
  const MoodCard({
    super.key,
    required this.mood,
    required this.onTap,
    this.size = 56,
  });

  final Mood mood;
  final VoidCallback onTap;

  final double size;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Image.asset(
                mood.assetPath,
                width: size,
                height: size,
                excludeFromSemantics: true,
              ),
              Text(mood.label),
            ],
          ),
        ),
      ),
    );
  }
}
