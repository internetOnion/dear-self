import 'package:dear_self/models/journal.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:flutter/foundation.dart';

class JournalViewModel extends ChangeNotifier {
  JournalViewModel(this._journalingService) {
    _journalingService.addListener(notifyListeners);
  }

  final JournalingService _journalingService;

  List<Journal> get journals => _journalingService.getAllJournals();

  bool get canDelete => journals.length > 1;

  bool isCurrent(Journal journal) =>
      journal.id == _journalingService.currentJournal.id;

  int entryCount(Journal journal) =>
      _journalingService.getEntriesByJournalId(journal.id).length;

  void switchTo(Journal journal) =>
      _journalingService.switchJournal(journal.id);

  void delete(Journal journal) => _journalingService.deleteJournal(journal.id);

  @override
  void dispose() {
    _journalingService.removeListener(notifyListeners);
    super.dispose();
  }
}
