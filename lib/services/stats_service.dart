import 'package:dear_self/models/entry.dart';
import 'package:dear_self/models/journal_stats.dart';
import 'package:dear_self/services/journaling_service.dart';

class StatsService {
  final JournalingService _journalingService;

  StatsService(this._journalingService);

  JournalStats getStatsForJournal(String journalId) {
    final entries = _journalingService.getEntriesByJournalId(journalId);
    return _calculate(entries);
  }

  JournalStats getStatsForMonth(String journalId, int year, int month) {
    final allEntries = _journalingService.getEntriesByJournalId(journalId);
    final List<Entry> monthEntries = [];

    for (final entry in allEntries) {
      if (entry.createdAt.year == year && entry.createdAt.month == month) {
        monthEntries.add(entry);
      }
    }

    return _calculate(monthEntries);
  }

  JournalStats _calculate(List<Entry> entries) {
    final Map<Mood, int> moodCounts = {};
    for (final mood in Mood.values) {
      moodCounts[mood] = 0;
    }

    final Set<String> uniqueDays = {};
    int totalWords = 0;

    for (final entry in entries) {
      moodCounts[entry.mood] = moodCounts[entry.mood]! + 1;

      final dayKey =
          '${entry.createdAt.year}-${entry.createdAt.month}-${entry.createdAt.day}';
      uniqueDays.add(dayKey);

      totalWords += _countWords(entry.title) + _countWords(entry.body);
    }

    return JournalStats(
      totalEntries: entries.length,
      totalDays: uniqueDays.length,
      totalWords: totalWords,
      moodCounts: moodCounts,
    );
  }

  int _countWords(String text) {
    final cleaned = text.replaceAll('\n', ' ');
    final parts = cleaned.split(' ');

    int count = 0;
    for (final word in parts) {
      if (word.isNotEmpty) {
        count++;
      }
    }
    return count;
  }
}
