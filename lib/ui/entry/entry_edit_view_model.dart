import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:flutter/foundation.dart';

class EntryEditViewModel extends ChangeNotifier {
  EntryEditViewModel.create(this._journalingService, this._mood)
    : _entry = null,
      createdAt = DateTime.now();

  factory EntryEditViewModel.edit(JournalingService service, String entryId) =>
      EntryEditViewModel._edit(service, service.getEntryById(entryId)!);

  EntryEditViewModel._edit(this._journalingService, Entry entry)
    : _entry = entry,
      _mood = entry.mood,
      createdAt = entry.createdAt;

  final JournalingService _journalingService;

  final Entry? _entry;
  final DateTime createdAt;

  Mood _mood;
  Mood get mood => _mood;

  bool get isCreating => _entry == null;
  String get initialTitle => _entry?.title ?? '';
  String get initialBody => _entry?.body ?? '';

  void changeMood(Mood mood) {
    _mood = mood;
    notifyListeners();
  }

  String? save({required String title, required String body}) {
    try {
      if (_entry != null) {
        _journalingService.updateEntry(
          _entry.id,
          title: title.trim(),
          body: body,
          mood: mood,
        );
      } else {
        _journalingService.createEntry(
          journalId: _journalingService.currentJournal.id,
          title: title.trim(),
          body: body,
          mood: mood,
        );
      }
      return null;
    } on ArgumentError catch (e) {
      return '${e.message}';
    }
  }
}
