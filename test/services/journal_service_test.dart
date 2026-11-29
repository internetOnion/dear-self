import 'package:dear_self/services/journal_service.dart';
import 'package:dear_self/services/memory_storage.dart';
import 'package:dear_self/services/service_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

final storageStart = DateTime.utc(2026, 1, 1);

Matcher throwsValidation(ValidationRule rule) =>
    throwsA(isA<ValidationException>().having((e) => e.rule, 'rule', rule));

final throwsNotFound = throwsA(isA<NotFoundException>());
final throwsConflict = throwsA(isA<ConflictException>());

void main() {
  late MemoryStorage memoryStorage;
  late JournalService journalService;
  late DateTime now;

  setUp(() {
    now = storageStart;
    memoryStorage = MemoryStorage(clock: () => storageStart);
    journalService = JournalService(memoryStorage, clock: () => now);
  });

  String defaultJournalId() => memoryStorage.getJournals().first.id;

  group('validateName', () {
    test('normal name is valid', () {
      expect(JournalService.validateName('Work'), isNull);
    });

    test('empty or whitespace returns nameEmpty', () {
      expect(JournalService.validateName(''), ValidationRule.nameEmpty);
      expect(JournalService.validateName('   '), ValidationRule.nameEmpty);
    });

    test('exactly maxNameLength is valid', () {
      expect(
        JournalService.validateName('a' * JournalService.maxNameLength),
        isNull,
      );
    });

    test('one over maxNameLength returns nameTooLong', () {
      expect(
        JournalService.validateName('a' * (JournalService.maxNameLength + 1)),
        ValidationRule.nameTooLong,
      );
    });

    test("surrounding whitespace doesn't count", () {
      expect(
        JournalService.validateName(
          "  ${"a" * JournalService.maxNameLength}  ",
        ),
        isNull,
      );
    });

    test('counts emoji as one character each', () {
      expect(
        JournalService.validateName('📓' * JournalService.maxNameLength),
        isNull,
      );
      expect(
        JournalService.validateName('📓' * (JournalService.maxNameLength + 1)),
        ValidationRule.nameTooLong,
      );
    });
  });

  group('create', () {
    test('valid name creates and stores the journal', () {
      now = DateTime.utc(2026, 3, 1);

      final journal = journalService.create('New Journal');

      expect(journal.name, 'New Journal');
      expect(journal.id, isNotEmpty);
      expect(journal.createdAt, DateTime.utc(2026, 3, 1));
      expect(memoryStorage.getJournal(journal.id), journal);
      expect(journalService.getAll(), hasLength(2));
    });

    test('trims surrounding whitespace from the name', () {
      final journal = journalService.create('  Work  ');

      expect(journal.name, 'Work');
    });

    test('empty name throws', () {
      expect(
        () => journalService.create(''),
        throwsValidation(ValidationRule.nameEmpty),
      );
    });

    test('whitespace-only name throws', () {
      expect(
        () => journalService.create('   '),
        throwsValidation(ValidationRule.nameEmpty),
      );
    });

    test('name of exactly maxNameLength is allowed', () {
      final name = 'a' * JournalService.maxNameLength;

      expect(journalService.create(name).name, name);
    });

    test('name longer than maxNameLength throws', () {
      final name = 'a' * (JournalService.maxNameLength + 1);

      expect(
        () => journalService.create(name),
        throwsValidation(ValidationRule.nameTooLong),
      );
    });

    test('padded max-length name is accepted and stored at the limit', () {
      final name = "  ${"a" * JournalService.maxNameLength}  ";

      expect(
        journalService.create(name).name,
        hasLength(JournalService.maxNameLength),
      );
    });

    test('duplicate name throws, ignoring case and whitespace', () {
      journalService.create('Work');

      expect(() => journalService.create('work'), throwsConflict);
      expect(() => journalService.create(' WORK '), throwsConflict);
    });

    test("cannot reuse the default journal's name", () {
      expect(
        () => journalService.create(JournalService.defaultName),
        throwsConflict,
      );
    });

    test('failed create stores nothing', () {
      expect(
        () => journalService.create(''),
        throwsValidation(ValidationRule.nameEmpty),
      );

      expect(journalService.getAll(), hasLength(1));
    });
  });

  group('rename', () {
    test('renames and stores the journal, keeping id and createdAt', () {
      final original = journalService.create('Work');

      final renamed = journalService.rename(original.id, '  Office  ');

      expect(renamed.id, original.id);
      expect(renamed.createdAt, original.createdAt);
      expect(renamed.name, 'Office');
      expect(memoryStorage.getJournal(original.id), renamed);
    });

    test('unknown id throws', () {
      expect(
        () => journalService.rename('missing', 'Anything'),
        throwsNotFound,
      );
    });

    test('unknown id is reported before an invalid name', () {
      expect(() => journalService.rename('missing', ''), throwsNotFound);
    });

    test('renaming to its own name is allowed', () {
      final journal = journalService.create('Work');

      expect(() => journalService.rename(journal.id, 'Work'), returnsNormally);
    });

    test('changing only the case of its own name is allowed', () {
      final journal = journalService.create('Work');

      expect(journalService.rename(journal.id, 'WORK').name, 'WORK');
    });

    test("renaming to another journal's name throws", () {
      final work = journalService.create('Work');
      journalService.create('Home');

      expect(() => journalService.rename(work.id, 'home'), throwsConflict);
    });

    test('invalid name throws and leaves the journal unchanged', () {
      final journal = journalService.create('Work');

      expect(
        () => journalService.rename(journal.id, '  '),
        throwsValidation(ValidationRule.nameEmpty),
      );
      expect(memoryStorage.getJournal(journal.id)!.name, 'Work');
    });
  });

  group('delete', () {
    test('deleting the last journal throws', () {
      expect(() => journalService.delete(defaultJournalId()), throwsConflict);
      expect(journalService.getAll(), hasLength(1));
    });

    test('deletes a journal when others remain', () {
      final work = journalService.create('Work');

      journalService.delete(work.id);

      expect(memoryStorage.getJournal(work.id), isNull);
      expect(journalService.getAll(), hasLength(1));
    });

    test('unknown id is a no-op', () {
      expect(() => journalService.delete('missing'), returnsNormally);
      expect(journalService.getAll(), hasLength(1));
    });
  });
}
