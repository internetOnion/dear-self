import 'package:dear_self/models/entry.dart';
import 'package:dear_self/ui/entry/mood/mood_card.dart';
import 'package:dear_self/ui/router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MoodSelectPage extends StatelessWidget {
  const MoodSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'How do you feel today?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                for (final mood in Mood.values)
                  MoodCard(
                    mood: mood,
                    // Replaces this page in the browser history on web.
                    onTap: () => Router.neglect(
                      context,
                      () => context.go(Routes.writeEntry(mood)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
