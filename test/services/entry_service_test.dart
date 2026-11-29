import 'package:dear_self/models/entry_photo.dart';
import 'package:dear_self/models/mood.dart';
import 'package:dear_self/services/entry_service.dart';
import 'package:dear_self/services/journal_service.dart';
import 'package:dear_self/services/memory_storage.dart';
import 'package:dear_self/services/service_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

final storageStart = DateTime.utc(2026, 1, 1);

List<EntryPhoto> makePhotos(int count) => List.generate(
  count,
  (i) => EntryPhoto(id: 'p-$i', relativePath: 'photos/$i.jpg', position: i),
);

Matcher throwsValidation(ValidationRule rule) =>
    throwsA(isA<ValidationException>().having((e) => e.rule, 'rule', rule));

final throwsNotFound = throwsA(isA<NotFoundException>());

void main() {
  late MemoryStorage memoryStorage;
  late EntryService entryService;
  late DateTime now;
  late String journalId;

  setUp(() {
    now = storageStart;
    memoryStorage = MemoryStorage(clock: () => storageStart);
    entryService = EntryService(memoryStorage, clock: () => now);
    journalId = memoryStorage.getJournals().first.id;
  });

  group('validators', () {
    group('validateContent', () {
      test('title only is valid', () {
        expect(EntryService.validateContent('Title', ''), isNull);
      });

      test('body only is valid', () {
        expect(EntryService.validateContent('', 'Body'), isNull);
      });

      test('both empty or whitespace returns contentEmpty', () {
        expect(
          EntryService.validateContent('', ''),
          ValidationRule.contentEmpty,
        );
        expect(
          EntryService.validateContent('  ', '\n\t '),
          ValidationRule.contentEmpty,
        );
      });
    });

    group('validateTitle', () {
      test('empty title is valid on its own', () {
        expect(EntryService.validateTitle(''), isNull);
      });

      test('exactly maxTitleLength is valid', () {
        expect(
          EntryService.validateTitle('a' * EntryService.maxTitleLength),
          isNull,
        );
      });

      test('one over maxTitleLength returns titleTooLong', () {
        expect(
          EntryService.validateTitle('a' * (EntryService.maxTitleLength + 1)),
          ValidationRule.titleTooLong,
        );
      });

      test("surrounding whitespace doesn't count", () {
        expect(
          EntryService.validateTitle(
            "  ${"a" * EntryService.maxTitleLength}  ",
          ),
          isNull,
        );
      });

      test('counts emoji as one character each', () {
        expect(
          EntryService.validateTitle('😀' * EntryService.maxTitleLength),
          isNull,
        );
        expect(
          EntryService.validateTitle('😀' * (EntryService.maxTitleLength + 1)),
          ValidationRule.titleTooLong,
        );
      });
    });

    group('validatePhotos', () {
      test('exactly maxPhotos is valid', () {
        expect(
          EntryService.validatePhotos(makePhotos(EntryService.maxPhotos)),
          isNull,
        );
      });

      test('one over maxPhotos returns tooManyPhotos', () {
        expect(
          EntryService.validatePhotos(makePhotos(EntryService.maxPhotos + 1)),
          ValidationRule.tooManyPhotos,
        );
      });
    });
  });

  group('create', () {
    test('valid entry is created and stored', () {
      now = DateTime.utc(2026, 3, 1);

      final entry = entryService.create(
        journalId: journalId,
        title: 'Today',
        body: 'It was a good day',
        mood: Mood.happy,
        sceneId: 'scene-1',
      );

      expect(entry.id, isNotEmpty);
      expect(entry.journalId, journalId);
      expect(entry.title, 'Today');
      expect(entry.body, 'It was a good day');
      expect(entry.mood, Mood.happy);
      expect(entry.sceneId, 'scene-1');
      expect(entry.createdAt, DateTime.utc(2026, 3, 1));
      expect(entry.updatedAt, DateTime.utc(2026, 3, 1));
      expect(memoryStorage.getEntry(entry.id), entry);
    });

    test('title only is allowed', () {
      expect(
        () => entryService.create(
          journalId: journalId,
          title: 'Title',
          body: '',
          sceneId: 'scene-1',
        ),
        returnsNormally,
      );
    });

    test('body only is allowed', () {
      expect(
        () => entryService.create(
          journalId: journalId,
          title: '',
          body: 'Body',
          sceneId: 'scene-1',
        ),
        returnsNormally,
      );
    });

    test('empty title and body throws', () {
      expect(
        () => entryService.create(
          journalId: journalId,
          title: '',
          body: '',
          sceneId: 'scene-1',
        ),
        throwsValidation(ValidationRule.contentEmpty),
      );
    });

    test('whitespace-only title and body throws', () {
      expect(
        () => entryService.create(
          journalId: journalId,
          title: '   ',
          body: '\n\t ',
          sceneId: 'scene-1',
        ),
        throwsValidation(ValidationRule.contentEmpty),
      );
    });

    test('unknown journal throws', () {
      expect(
        () => entryService.create(
          journalId: 'missing',
          title: 'Title',
          body: 'Body',
          sceneId: 'scene-1',
        ),
        throwsNotFound,
      );
    });

    test('empty sceneId is a programming error', () {
      for (final sceneId in ['', '   ']) {
        expect(
          () => entryService.create(
            journalId: journalId,
            title: 'Title',
            body: 'Body',
            sceneId: sceneId,
          ),
          throwsArgumentError,
        );
      }
      expect(memoryStorage.getEntries(), isEmpty);
    });

    test('title longer than maxTitleLength throws', () {
      expect(
        () => entryService.create(
          journalId: journalId,
          title: 'a' * (EntryService.maxTitleLength + 1),
          body: '',
          sceneId: 'scene-1',
        ),
        throwsValidation(ValidationRule.titleTooLong),
      );
    });

    test('title is stored trimmed', () {
      final entry = entryService.create(
        journalId: journalId,
        title: '  Hello  ',
        body: '',
        sceneId: 'scene-1',
      );

      expect(entry.title, 'Hello');
      expect(memoryStorage.getEntry(entry.id)!.title, 'Hello');
    });

    test('padded max-length title is accepted and stored at the limit', () {
      final entry = entryService.create(
        journalId: journalId,
        title: "   ${"a" * EntryService.maxTitleLength}   ",
        body: '',
        sceneId: 'scene-1',
      );

      expect(entry.title.length, EntryService.maxTitleLength);
    });

    test('body is stored exactly as written', () {
      final entry = entryService.create(
        journalId: journalId,
        title: '',
        body: '  indented\n\n',
        sceneId: 'scene-1',
      );

      expect(entry.body, '  indented\n\n');
    });

    test('exactly maxPhotos photos is allowed', () {
      final entry = entryService.create(
        journalId: journalId,
        title: 'Title',
        body: '',
        sceneId: 'scene-1',
        photos: makePhotos(EntryService.maxPhotos),
      );

      expect(entry.photos, hasLength(EntryService.maxPhotos));
    });

    test('more than maxPhotos photos throws', () {
      expect(
        () => entryService.create(
          journalId: journalId,
          title: 'Title',
          body: '',
          sceneId: 'scene-1',
          photos: makePhotos(EntryService.maxPhotos + 1),
        ),
        throwsValidation(ValidationRule.tooManyPhotos),
      );
    });

    test('failed create stores nothing', () {
      expect(
        () => entryService.create(
          journalId: journalId,
          title: '',
          body: '',
          sceneId: 'scene-1',
        ),
        throwsValidation(ValidationRule.contentEmpty),
      );

      expect(memoryStorage.getEntries(), isEmpty);
    });
  });

  group('update', () {
    late String entryId;

    setUp(() {
      entryId = entryService
          .create(
            journalId: journalId,
            title: 'Original',
            body: 'Body',
            sceneId: 'scene-1',
          )
          .id;
    });

    test('keeps createdAt and bumps updatedAt', () {
      final original = memoryStorage.getEntry(entryId)!;
      now = DateTime.utc(2026, 5, 1);

      final updated = entryService.update(
        original.copyWith(
          title: 'Edited',
          createdAt: DateTime.utc(1999, 1, 1), // caller can't overwrite this
        ),
      );

      expect(updated.title, 'Edited');
      expect(updated.createdAt, original.createdAt);
      expect(updated.updatedAt, DateTime.utc(2026, 5, 1));
      expect(memoryStorage.getEntry(entryId), updated);
    });

    test('title is stored trimmed', () {
      final original = memoryStorage.getEntry(entryId)!;

      final updated = entryService.update(original.copyWith(title: '  New  '));

      expect(updated.title, 'New');
      expect(memoryStorage.getEntry(entryId)!.title, 'New');
    });

    test('empty title and body throws and leaves the entry unchanged', () {
      final original = memoryStorage.getEntry(entryId)!;

      expect(
        () => entryService.update(original.copyWith(title: '', body: ' ')),
        throwsValidation(ValidationRule.contentEmpty),
      );
      expect(memoryStorage.getEntry(entryId), original);
    });

    test('title longer than maxTitleLength throws', () {
      final original = memoryStorage.getEntry(entryId)!;

      expect(
        () => entryService.update(
          original.copyWith(title: 'a' * (EntryService.maxTitleLength + 1)),
        ),
        throwsValidation(ValidationRule.titleTooLong),
      );
    });

    test('more than maxPhotos photos throws', () {
      final original = memoryStorage.getEntry(entryId)!;

      expect(
        () => entryService.update(
          original.copyWith(photos: makePhotos(EntryService.maxPhotos + 1)),
        ),
        throwsValidation(ValidationRule.tooManyPhotos),
      );
    });

    test('a changed journalId is ignored', () {
      final original = memoryStorage.getEntry(entryId)!;
      final other = JournalService(memoryStorage).create('Other');

      final updated = entryService.update(
        original.copyWith(journalId: other.id, title: 'Edited'),
      );

      expect(updated.journalId, original.journalId);
      expect(updated.title, 'Edited');
      expect(memoryStorage.getEntries(journalId: other.id), isEmpty);
    });

    test('empty sceneId is a programming error', () {
      final original = memoryStorage.getEntry(entryId)!;

      expect(
        () => entryService.update(original.copyWith(sceneId: ' ')),
        throwsArgumentError,
      );
      expect(memoryStorage.getEntry(entryId), original);
    });

    test('unknown entry id throws NotFoundException and stores nothing', () {
      final ghost = memoryStorage
          .getEntry(entryId)!
          .copyWith(id: 'never-saved');

      expect(() => entryService.update(ghost), throwsNotFound);
      expect(memoryStorage.getEntry('never-saved'), isNull);
    });

    test('unknown entry is reported before invalid fields', () {
      final ghost = memoryStorage
          .getEntry(entryId)!
          .copyWith(id: 'never-saved', title: '', body: '');

      expect(() => entryService.update(ghost), throwsNotFound);
    });
  });

  group('photos', () {
    // Photos as a caller might build them: no entryId, positions out of order.
    final unlinked = [
      const EntryPhoto(id: 'a', relativePath: 'a.jpg', position: 7),
      const EntryPhoto(id: 'b', relativePath: 'b.jpg', entryId: 'wrong'),
      const EntryPhoto(id: 'c', relativePath: 'c.jpg', position: 2),
    ];

    void expectLinked(List<EntryPhoto> photos, String entryId) {
      expect(photos.map((p) => p.id), ['a', 'b', 'c']);
      expect(photos.map((p) => p.entryId), everyElement(entryId));
      expect(photos.map((p) => p.position), [0, 1, 2]);
    }

    test('create links photos to the new entry, in list order', () {
      final entry = entryService.create(
        journalId: journalId,
        title: 'Title',
        body: '',
        sceneId: 'scene-1',
        photos: unlinked,
      );

      expectLinked(entry.photos, entry.id);
      expectLinked(memoryStorage.getEntry(entry.id)!.photos, entry.id);
    });

    test('update relinks photos and renumbers positions', () {
      final entry = entryService.create(
        journalId: journalId,
        title: 'Title',
        body: '',
        sceneId: 'scene-1',
      );

      final updated = entryService.update(entry.copyWith(photos: unlinked));

      expectLinked(updated.photos, entry.id);
      expectLinked(memoryStorage.getEntry(entry.id)!.photos, entry.id);
    });

    test('reordering photos on update renumbers them', () {
      final entry = entryService.create(
        journalId: journalId,
        title: 'Title',
        body: '',
        sceneId: 'scene-1',
        photos: unlinked,
      );

      final updated = entryService.update(
        entry.copyWith(photos: entry.photos.reversed.toList()),
      );

      expect(updated.photos.map((p) => p.id), ['c', 'b', 'a']);
      expect(updated.photos.map((p) => p.position), [0, 1, 2]);
    });

    test('photo paths are kept as given', () {
      final entry = entryService.create(
        journalId: journalId,
        title: 'Title',
        body: '',
        sceneId: 'scene-1',
        photos: unlinked,
      );

      expect(entry.photos.map((p) => p.relativePath), [
        'a.jpg',
        'b.jpg',
        'c.jpg',
      ]);
    });
  });
}
