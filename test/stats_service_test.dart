import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/services/stats_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late JournalingService journalingService;
  late StatsService statsService;
  late String journalId;

  setUp(() {
    journalingService = JournalingService();
    statsService = StatsService(journalingService);
    journalingService.createJournal('Work');
    journalId = journalingService.getAllJournals().last.id;
  });

  test('empty journal has zero stats', () {
    final stats = statsService.getStatsForJournal(journalId);

    expect(stats.totalEntries, 0);
    expect(stats.totalDays, 0);
    expect(stats.totalWords, 0);
    expect(stats.moodCounts[Mood.good], 0);
  });

  test('counts entries, days, words, and moods', () {
    journalingService.createEntry(
      journalId: journalId,
      title: 'Good day',
      body: 'I am happy',
      mood: Mood.good,
    );
    journalingService.createEntry(
      journalId: journalId,
      title: 'Great',
      body: 'Loved today',
      mood: Mood.great,
    );

    final stats = statsService.getStatsForJournal(journalId);

    expect(stats.totalEntries, 2);
    expect(stats.totalDays, 1);
    expect(stats.totalWords, 8);
    expect(stats.moodCounts[Mood.good], 1);
    expect(stats.moodCounts[Mood.great], 1);
    expect(stats.moodCounts[Mood.low], 0);
  });

  test('month stats only includes entries from that month', () {
    journalingService.createEntry(
      journalId: journalId,
      title: 'Today',
      body: 'Hello world',
      mood: Mood.okay,
    );

    final now = DateTime.now();
    final thisMonth = statsService.getStatsForMonth(
      journalId,
      now.year,
      now.month,
    );
    final oldMonth = statsService.getStatsForMonth(journalId, now.year - 1, 1);

    expect(thisMonth.totalEntries, 1);
    expect(thisMonth.totalWords, 3);
    expect(oldMonth.totalEntries, 0);
  });

  test('word count handles multiple spaces and new lines', () {
    journalingService.createEntry(
      journalId: journalId,
      title: 'Hello   world',
      body: 'Line one\nLine  two',
      mood: Mood.good,
    );

    final stats = statsService.getStatsForJournal(journalId);

    expect(stats.totalWords, 6);
  });
}
