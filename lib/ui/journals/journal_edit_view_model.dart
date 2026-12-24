import 'package:dear_self/models/journal.dart';
import 'package:dear_self/services/journaling_service.dart';

class JournalEditViewModel {
  JournalEditViewModel.create(this._journalingService) : _journal = null;

  JournalEditViewModel.edit(this._journalingService, String journalId)
    : _journal = _journalingService.getJournalById(journalId)!;

  final JournalingService _journalingService;
  final Journal? _journal;

  bool get isCreating => _journal == null;
  String get initialName => _journal?.name ?? '';

  String? save(String name) {
    try {
      if (_journal != null) {
        _journalingService.updateJournal(_journal.id, name);
      } else {
        _journalingService.createJournal(name);
      }
      return null;
    } on ArgumentError catch (e) {
      return '${e.message}';
    }
  }
}
