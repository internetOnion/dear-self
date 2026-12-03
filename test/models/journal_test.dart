import 'package:dear_self/models/journal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Journal', () {
    final createdAt = DateTime.utc(2026, 1, 1);
    final journal = Journal(
      id: 'j-1',
      name: 'My Journal',
      createdAt: createdAt,
    );

    test('should assign properties correctly', () {
      expect(journal.id, 'j-1');
      expect(journal.name, 'My Journal');
      expect(journal.createdAt, createdAt);
    });

    test('copyWith updates only provided fields', () {
      final updated = journal.copyWith(name: 'Travel');

      expect(updated.id, 'j-1');
      expect(updated.name, 'Travel');
      expect(updated.createdAt, createdAt);
    });
  });
}
