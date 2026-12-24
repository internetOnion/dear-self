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

    service.createEntry(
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
    service.createEntry(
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
    service.createEntry(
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

  test('create journal with empty name throws error', () {
    expect(() => service.createJournal(''), throwsArgumentError);
    expect(() => service.createJournal('   '), throwsArgumentError);
  });

  test('create journal with name too long throws error', () {
    final longName = 'a' * 101;
    expect(() => service.createJournal(longName), throwsArgumentError);
  });

  test('update journal with empty name throws error', () {
    final journal = service.getAllJournals().first;

    expect(() => service.updateJournal(journal.id, ''), throwsArgumentError);
  });

  test('update journal with wrong id throws error', () {
    expect(
      () => service.updateJournal('wrong-id', 'New Name'),
      throwsException,
    );
  });

  test('create entry with empty title throws error', () {
    final journal = service.getAllJournals().first;

    expect(
      () => service.createEntry(
        journalId: journal.id,
        title: '   ',
        body: 'Body',
        mood: Mood.okay,
      ),
      throwsArgumentError,
    );
  });

  test('create entry with title too long throws error', () {
    final journal = service.getAllJournals().first;
    final longTitle = 'a' * 1001;

    expect(
      () => service.createEntry(
        journalId: journal.id,
        title: longTitle,
        body: 'Some body',
        mood: Mood.okay,
      ),
      throwsArgumentError,
    );
  });

  test('create entry with body too long throws error', () {
    final journal = service.getAllJournals().first;
    final longBody = 'a' * 10001;

    expect(
      () => service.createEntry(
        journalId: journal.id,
        title: 'Title',
        body: longBody,
        mood: Mood.okay,
      ),
      throwsArgumentError,
    );
  });

  test('create entry with wrong journal id throws error', () {
    expect(
      () => service.createEntry(
        journalId: 'wrong-id',
        title: 'Title',
        body: 'Body',
        mood: Mood.good,
      ),
      throwsException,
    );
  });

  test('update entry with wrong id throws error', () {
    expect(
      () => service.updateEntry('wrong-id', title: 'New Title'),
      throwsException,
    );
  });

  test('create entry with empty body', () {
    final journal = service.getAllJournals().first;
    service.createEntry(
      journalId: journal.id,
      title: 'Title',
      body: '',
      mood: Mood.okay,
    );

    expect(service.getAllEntries().single.body, isEmpty);
  });

  test('update entry with empty title throws error', () {
    final journal = service.getAllJournals().first;
    service.createEntry(
      journalId: journal.id,
      title: 'Title',
      body: 'Body',
      mood: Mood.okay,
    );
    final entry = service.getAllEntries().first;

    expect(
      () => service.updateEntry(entry.id, title: '   '),
      throwsArgumentError,
    );
  });

  test('switch journal', () {
    expect(service.currentJournal.id, service.getAllJournals().first.id);

    service.createJournal('Work');
    final work = service.getAllJournals().last;
    service.switchJournal(work.id);

    expect(service.currentJournal.id, work.id);
  });

  test('switch to journal with wrong id throws error', () {
    expect(() => service.switchJournal('wrong-id'), throwsException);
  });

  test('delete current journal switches to a remaining one', () {
    service.createJournal('Work');
    final [first, work] = service.getAllJournals();
    service.switchJournal(work.id);

    service.deleteJournal(work.id);

    expect(service.currentJournal.id, first.id);
  });

  test('delete another journal keeps the current one', () {
    service.createJournal('Work');
    final [first, work] = service.getAllJournals();
    service.switchJournal(work.id);

    service.deleteJournal(first.id);

    expect(service.currentJournal.id, work.id);
  });

  test('delete the only journal throws error', () {
    final journal = service.getAllJournals().single;

    expect(() => service.deleteJournal(journal.id), throwsStateError);
    expect(service.getAllJournals().length, 1);
  });
}
