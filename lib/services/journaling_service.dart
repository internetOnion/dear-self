import 'package:dear_self/models/entry.dart';
import 'package:dear_self/models/journal.dart';
import 'package:flutter/foundation.dart';

class JournalingService extends ChangeNotifier {
  final List<Journal> _journals;
  final List<Entry> _entries = [];
  final int _maxJournalNameLength = 100;
  final int _maxEntryTitleLength = 1000;
  final int _maxEntryBodyLength = 10000;

  late String _currentJournalId;

  JournalingService() : _journals = [Journal('Your Journal')] {
    _currentJournalId = _journals.first.id;
  }

  Journal get currentJournal => getJournalById(_currentJournalId)!;

  void switchJournal(String id) {
    if (getJournalById(id) == null) {
      throw Exception("Journal doesn't exist");
    }

    _currentJournalId = id;
    notifyListeners();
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
    if (getJournalById(id) == null) return;
    if (_journals.length == 1) {
      throw StateError('Cannot delete the only journal');
    }

    _entries.removeWhere((e) => e.journalId == id);
    _journals.removeWhere((j) => j.id == id);
    if (_currentJournalId == id) {
      _currentJournalId = _journals.first.id;
    }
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
    _validateEntryTitle(title);
    _validateEntryBody(body);
  }

  void _validateEntryTitle(String title) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Entry title cannot be empty');
    }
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
