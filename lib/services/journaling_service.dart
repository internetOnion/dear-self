import 'package:dear_self/models/entry.dart';
import 'package:dear_self/models/journal.dart';
import 'package:flutter/foundation.dart';

class JournalingService extends ChangeNotifier {
  final List<Journal> _journals;
  final List<Entry> _entries = [];
  final int _maxJournalNameLength = 100;
  final int _maxEntryTitleLength = 1000;
  final int _maxEntryBodyLength = 10000;

  JournalingService() : _journals = [Journal('Journal')] {
    const samples = [
      ('Slow start', 'Woke up late and skipped breakfast.', Mood.low),
      (
        'Morning walk',
        'The air was cool and the streets were quiet.',
        Mood.good,
      ),
      ('Deadline day', 'Too much to do and not enough hours.', Mood.awful),
      ('Coffee with a friend', 'We talked for two hours.', Mood.great),
      ('Just a Tuesday', 'Nothing much happened, which was fine.', Mood.okay),
      ('Rainy evening', 'Stayed in and read a few chapters.', Mood.good),
      ('Poor sleep', 'Kept waking up. Foggy all day.', Mood.low),
      (
        'Finished it',
        'Finally shipped the thing I kept putting off.',
        Mood.great,
      ),
      ('Cooking again', 'Tried a new recipe. Needs more salt.', Mood.okay),
      ('Grateful', 'A quiet dinner at home with family.', Mood.good),
    ];
    _entries.addAll([
      for (final (title, body, mood) in samples)
        Entry(
          journalId: _journals.first.id,
          title: title,
          body: body,
          mood: mood,
          createdAt: DateTime.now(),
        ),
    ]);
  }

  List<Journal> getAllJournals() => List.of(_journals);

  List<Entry> getEntriesByJournalId(String id) =>
      _entries.where((e) => e.journalId == id).toList();

  Journal? getJournalById(String id) =>
      _journals.where((j) => j.id == id).firstOrNull;

  void createJournal(String name) {
    final String trimName = name.trim();
    if (trimName.isEmpty) {
      throw ArgumentError('Journal name cannot be empty');
    } else if (trimName.length > _maxJournalNameLength) {
      throw ArgumentError(
        'Journal name length cannot be larger than $_maxJournalNameLength',
      );
    }

    Journal newJournal = Journal(trimName);
    _journals.add(newJournal);
    notifyListeners();
  }

  void updateJournal(String id, String name) {
    final String trimName = name.trim();
    if (trimName.isEmpty) {
      throw ArgumentError('Journal name cannot be empty');
    } else if (trimName.length > _maxJournalNameLength) {
      throw ArgumentError(
        'Journal name length cannot be larger than $_maxJournalNameLength',
      );
    }

    int index = _journals.indexWhere((j) => j.id == id);
    if (index == -1) {
      throw Exception("Journal doesn't exist");
    }

    _journals[index] = _journals[index].copyWith(name: trimName);
    notifyListeners();
  }

  void deleteJournal(String id) {
    _entries.removeWhere((e) => e.journalId == id);
    _journals.removeWhere((j) => j.id == id);
    notifyListeners();
  }

  List<Entry> getAllEntries() => List.of(_entries);

  Entry? getEntryById(String id) =>
      _entries.where((e) => e.id == id).firstOrNull;

  Entry createEntry({
    required String journalId,
    required String title,
    required String body,
    required Mood mood,
  }) {
    _validateEntry(title, body);

    Journal? journal = getJournalById(journalId);
    if (journal == null) {
      throw Exception('Journal does not exist');
    }

    Entry newEntry = Entry(
      journalId: journalId,
      title: title,
      body: body,
      mood: mood,
      createdAt: DateTime.now(),
    );
    _entries.add(newEntry);
    notifyListeners();

    return newEntry;
  }

  void updateEntry(String id, {String? title, String? body, Mood? mood}) {
    int index = _entries.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw Exception('Entry does not exist');
    }

    Entry updatedEntry = _entries[index].copyWith(
      title: title,
      body: body,
      mood: mood,
    );
    _validateEntry(updatedEntry.title, updatedEntry.body);
    _entries[index] = updatedEntry;
    notifyListeners();
  }

  void deleteEntry(String id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void _validateEntry(String title, String body) {
    _validateEntryContent(title, body);
    _validateEntryTitle(title);
    _validateEntryBody(body);
  }

  void _validateEntryContent(String title, String body) {
    if (body.trim().isEmpty && title.trim().isEmpty) {
      throw ArgumentError('Entry must have a title or a body');
    }
  }

  void _validateEntryTitle(String title) {
    if (title.length > _maxEntryTitleLength) {
      throw ArgumentError(
        'title cannot exceed $_maxEntryTitleLength characters',
      );
    }
  }

  void _validateEntryBody(String body) {
    if (body.length > _maxEntryBodyLength) {
      throw ArgumentError('body cannot exceed $_maxEntryBodyLength characters');
    }
  }
}
