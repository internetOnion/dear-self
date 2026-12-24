import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:flutter/foundation.dart';

class EntryPreviewViewModel extends ChangeNotifier {
  EntryPreviewViewModel(this._journalingService, String entryId)
    : _entry = _journalingService.getEntryById(entryId)! {
    _journalingService.addListener(_refresh);
  }

  final JournalingService _journalingService;

  Entry _entry;
  Entry get entry => _entry;

  void delete() => _journalingService.deleteEntry(_entry.id);

  // keep preview up to date
  void _refresh() {
    final latest = _journalingService.getEntryById(_entry.id);
    if (latest == null) return;
    _entry = latest;
    notifyListeners();
  }

  @override
  void dispose() {
    _journalingService.removeListener(_refresh);
    super.dispose();
  }
}
