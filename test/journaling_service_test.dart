import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late JournalingService service;

  setUp(() {
    service = JournalingService();
  });

  test('create journal', () {
    service.createJournal('Travel');

    final journals = service.getAllJournals();
    expect(journals.length, 2);
    expect(journals.last.name, 'Travel');
  });

  test('update journal', () {
    final journal = service.getAllJournals().first;

    service.updateJournal(journal.id, 'My Daily Journal');

    final updated = service.getJournalById(journal.id);
    expect(updated?.name, 'My Daily Journal');
  });

  test('delete journal', () {
    service.createJournal('Work');
    final workJournal = service.getAllJournals().last;

    service.deleteJournal(workJournal.id);

    expect(service.getAllJournals().length, 1);
    expect(service.getJournalById(workJournal.id), isNull);
  });

  test('create entry', () {
    final journal = service.getAllJournals().first;

    service.addEntry(
      journalId: journal.id,
      title: 'Good Day',
      body: 'Had coffee with friends.',
      mood: Mood.good,
    );

    final entries = service.getAllEntries();
    expect(entries.length, 1);
    expect(entries.first.title, 'Good Day');
    expect(entries.first.body, 'Had coffee with friends.');
    expect(entries.first.mood, Mood.good);
  });

  test('update entry', () {
    final journal = service.getAllJournals().first;
    service.addEntry(
      journalId: journal.id,
      title: 'Old Title',
      body: 'Old Body',
      mood: Mood.okay,
    );
    final entry = service.getAllEntries().first;

    service.updateEntry(
      entry.id,
      title: 'New Title',
      body: 'New Body',
      mood: Mood.great,
    );

    final updated = service.getEntryById(entry.id);
    expect(updated?.title, 'New Title');
    expect(updated?.body, 'New Body');
    expect(updated?.mood, Mood.great);
  });

  test('delete entry', () {
    final journal = service.getAllJournals().first;
    service.addEntry(
      journalId: journal.id,
      title: 'Temp Entry',
      body: 'Delete me',
      mood: Mood.low,
    );
    final entry = service.getAllEntries().first;

    service.deleteEntry(entry.id);

    expect(service.getAllEntries().length, 0);
    expect(service.getEntryById(entry.id), isNull);
  });
}
