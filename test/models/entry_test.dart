import 'package:dear_self/models/entry.dart';
import 'package:dear_self/models/mood.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Entry', () {
    final createdAt = DateTime.utc(2026, 1, 1);
    final updatedAt = DateTime.utc(2026, 1, 2);

    final entry = Entry(
      id: 'e-1',
      journalId: 'j-1',
      title: 'A good day',
      body: 'Went for a walk',
      mood: Mood.happy,
      sceneId: 's-1',
      createdAt: createdAt,
      updatedAt: updatedAt,
      photos: const ['photos/p-1.jpg', 'photos/p-2.jpg'],
    );

    test('should assign properties correctly', () {
      expect(entry.id, 'e-1');
      expect(entry.journalId, 'j-1');
      expect(entry.title, 'A good day');
      expect(entry.body, 'Went for a walk');
      expect(entry.mood, Mood.happy);
      expect(entry.sceneId, 's-1');
      expect(entry.createdAt, createdAt);
      expect(entry.updatedAt, updatedAt);
      expect(entry.photos, ['photos/p-1.jpg', 'photos/p-2.jpg']);
    });

    test('should default mood to null and photos to empty', () {
      final minimal = Entry(
        id: 'e-1',
        journalId: 'j-1',
        title: '',
        body: '',
        sceneId: 's-1',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      expect(minimal.mood, isNull);
      expect(minimal.photos, isEmpty);
    });

    test('displayTitle uses title or falls back to first non-empty body line', () {
      expect(entry.displayTitle, 'A good day');

      final noTitle = entry.copyWith(
        title: '   ',
        body: '\n  \nFirst line\nSecond line',
      );
      expect(noTitle.displayTitle, 'First line');
    });

    test('copyWith updates only provided fields', () {
      final updated = entry.copyWith(title: 'Other', sceneId: 's-2');

      expect(updated.title, 'Other');
      expect(updated.sceneId, 's-2');
      expect(updated.id, entry.id);
      expect(updated.body, entry.body);
      expect(updated.mood, entry.mood);
      expect(updated.photos, entry.photos);
    });

    test('copyWith clears mood when clearMood is true', () {
      final cleared = entry.copyWith(clearMood: true);

      expect(cleared.mood, isNull);
    });
  });
}
