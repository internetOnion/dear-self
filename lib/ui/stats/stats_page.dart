import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/services/stats_service.dart';
import 'package:dear_self/ui/widgets/mood_icon.dart';
import 'package:dear_self/utils/date.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key, required this.service});

  final JournalingService service;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final statsService = StatsService(service);
    final journal = service.currentJournal;
    final stats = statsService.getStatsForMonth(
      journal.id,
      now.year,
      now.month,
    );

    int maxCount = 1;
    for (final count in stats.moodCounts.values) {
      if (count > maxCount) {
        maxCount = count;
      }
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close),
        ),
        title: Text(Date.monthYear(now)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mood Count (${journal.name})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final mood in Mood.values)
                  Column(
                    children: [
                      Container(
                        width: 24,
                        height: (stats.moodCounts[mood]! / maxCount) * 100 + 4,
                        color: Colors.black,
                      ),
                      const SizedBox(height: 8),
                      MoodIcon(mood: mood, size: 32),
                      Text('${stats.moodCounts[mood]}'),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 32),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Total Entries'),
                    trailing: Text('${stats.totalEntries}'),
                  ),
                  ListTile(
                    title: const Text('Total Days'),
                    trailing: Text('${stats.totalDays}'),
                  ),
                  ListTile(
                    title: const Text('Total Words'),
                    trailing: Text('${stats.totalWords}'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
