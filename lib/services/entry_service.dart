import 'package:characters/characters.dart';
import 'package:dear_self/models/entry.dart';
import 'package:dear_self/models/entry_photo.dart';
import 'package:dear_self/models/mood.dart';
import 'package:dear_self/services/memory_storage.dart';
import 'package:dear_self/services/service_exceptions.dart';
import 'package:uuid/uuid.dart';

class EntryService {
  final MemoryStorage _storage;
  final DateTime Function() _clock;

  static const int maxTitleLength = 100;
  static const int maxPhotos = 5;

  EntryService(this._storage, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static List<Entry> filter(List<Entry> entries, String query) {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) {
      return List<Entry>.from(entries);
    }

    final List<Entry> result = [];
    for (final entry in entries) {
      final inTitle = entry.title.toLowerCase().contains(keyword);
      final inBody = entry.body.toLowerCase().contains(keyword);
      if (inTitle || inBody) {
        result.add(entry);
      }
    }

    return result;
  }

  List<Entry> getTimeline({String? journalId}) =>
      _storage.getEntries(journalId: journalId);

  List<Entry> search(String query, {String? journalId}) {
    final entries = getTimeline(journalId: journalId);
    return filter(entries, query);
  }

  Entry? getById(String id) => _storage.getEntry(id);

  Entry? getNewest() {
    final entries = _storage.getEntries();
    if (entries.isEmpty) {
      return null;
    }

    return entries.first;
  }

  Entry create({
    required String journalId,
    required String title,
    required String body,
    Mood? mood,
    required String sceneId,
    List<EntryPhoto> photos = const [],
  }) {
    final trimmedTitle = title.trim();

    _validateEntry(
      journalId: journalId,
      title: trimmedTitle,
      body: body,
      sceneId: sceneId,
      photos: photos,
    );

    final id = const Uuid().v4();
    final now = _clock();
    final entry = Entry(
      id: id,
      journalId: journalId,
      title: trimmedTitle,
      body: body,
      mood: mood,
      sceneId: sceneId,
      createdAt: now,
      updatedAt: now,
      photos: _linkPhotos(id, photos),
    );

    _storage.saveEntry(entry);
    return entry;
  }

  Entry update(Entry entry) {
    final existing = _storage.getEntry(entry.id);
    if (existing == null) {
      throw NotFoundException('Entry not found: ${entry.id}');
    }

    final trimmedTitle = entry.title.trim();

    _validateEntry(
      journalId: existing.journalId,
      title: trimmedTitle,
      body: entry.body,
      sceneId: entry.sceneId,
      photos: entry.photos,
    );

    final updated = entry.copyWith(
      journalId: existing.journalId,
      title: trimmedTitle,
      createdAt: existing.createdAt,
      updatedAt: _clock(),
      photos: _linkPhotos(entry.id, entry.photos),
    );

    _storage.saveEntry(updated);
    return updated;
  }

  void delete(String id) {
    _storage.deleteEntry(id);
  }

  static List<EntryPhoto> _linkPhotos(
    String entryId,
    List<EntryPhoto> photos,
  ) => [
    for (final (i, photo) in photos.indexed)
      photo.copyWith(entryId: entryId, position: i),
  ];

  void _validateEntry({
    required String journalId,
    required String title,
    required String body,
    required String sceneId,
    required List<EntryPhoto> photos,
  }) {
    if (_storage.getJournal(journalId) == null) {
      throw NotFoundException('Journal not found: $journalId');
    }

    if (sceneId.trim().isEmpty) {
      throw ArgumentError.value(sceneId, 'sceneId', 'must not be empty');
    }

    final violation =
        validateContent(title, body) ??
        validateTitle(title) ??
        validatePhotos(photos);

    if (violation != null) throw ValidationException(violation);
  }

  static ValidationRule? validateContent(String title, String body) =>
      (title.trim().isEmpty && body.trim().isEmpty)
      ? ValidationRule.contentEmpty
      : null;

  static ValidationRule? validateTitle(String title) =>
      title.trim().characters.length > maxTitleLength
      ? ValidationRule.titleTooLong
      : null;

  static ValidationRule? validatePhotos(List<EntryPhoto> photos) =>
      photos.length > maxPhotos ? ValidationRule.tooManyPhotos : null;
}
