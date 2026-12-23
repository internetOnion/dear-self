import 'package:dear_self/models/entry.dart';

class JournalStats {
  final int totalEntries;
  final int totalDays;
  final int totalWords;
  final Map<Mood, int> moodCounts;

  const JournalStats({
    required this.totalEntries,
    required this.totalDays,
    required this.totalWords,
    required this.moodCounts,
  });
}
