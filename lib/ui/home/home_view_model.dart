import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:flutter/foundation.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._journalingService) {
    _journalingService.addListener(notifyListeners);
  }

  final JournalingService _journalingService;

  List<Entry> get entries {
    final list = _journalingService.getAllEntries();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  void dispose() {
    _journalingService.removeListener(notifyListeners);
    super.dispose();
  }
}
