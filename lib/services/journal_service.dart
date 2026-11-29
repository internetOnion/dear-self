import 'package:characters/characters.dart';
import 'package:dear_self/models/journal.dart';
import 'package:dear_self/services/memory_storage.dart';
import 'package:dear_self/services/service_exceptions.dart';
import 'package:uuid/uuid.dart';

class JournalService {
  final MemoryStorage _storage;
  final DateTime Function() _clock;

  static const int maxNameLength = 30;
  static const String defaultName = 'My Journal';

  JournalService(this._storage, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  // check format only
  static ValidationRule? validateName(String name) {
    final trimmed = name.trim();

    if (trimmed.isEmpty) {
      return ValidationRule.nameEmpty;
    }
    if (trimmed.characters.length > maxNameLength) {
      return ValidationRule.nameTooLong;
    }

    return null;
  }

  // check format and uniqueness
  void _validateName(String name, {String? exceptId}) {
    final violation = validateName(name);
    if (violation != null) throw ValidationException(violation);

    final lowered = name.toLowerCase();
    for (final journal in _storage.getJournals()) {
      if (journal.name.toLowerCase() == lowered) {
        throw ConflictException('A journal named "$name" already exists');
      }
    }
  }

  List<Journal> getAll() {
    return _storage.getJournals();
  }

  Journal create(String name) {
    final trimmed = name.trim();
    _validateName(trimmed);

    final journal = Journal(
      id: const Uuid().v4(),
      name: trimmed,
      createdAt: _clock(),
    );

    _storage.saveJournal(journal);
    return journal;
  }

  Journal rename(String id, String newName) {
    final existing = _storage.getJournal(id);
    if (existing == null) {
      throw NotFoundException('Journal not found: $id');
    }

    final trimmed = newName.trim();
    _validateName(trimmed, exceptId: id);

    final updated = existing.copyWith(name: trimmed);
    _storage.saveJournal(updated);

    return updated;
  }

  int countEntries(String id) {
    return _storage.getEntries(journalId: id).length;
  }

  void delete(String id) {
    final journals = _storage.getJournals();
    if (journals.length <= 1 && _storage.getJournal(id) != null) {
      throw const ConflictException('Cannot delete the last journal');
    }

    _storage.deleteJournal(id);
  }
}
