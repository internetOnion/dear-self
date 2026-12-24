import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:flutter/foundation.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._journalingService) {
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _journalingService.addListener(notifyListeners);
  }

  final JournalingService _journalingService;
  late DateTime _selectedMonth;

  DateTime get selectedMonth => _selectedMonth;

  String get journalName => _journalingService.currentJournal.name;

  List<Entry> get _journalEntries => _journalingService.getEntriesByJournalId(
    _journalingService.currentJournal.id,
  );

  bool get isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year && _selectedMonth.month == now.month;
  }

  List<Entry> get entries {
    final List<Entry> filtered = [];

    for (final entry in _journalEntries) {
      if (entry.createdAt.year == _selectedMonth.year &&
          entry.createdAt.month == _selectedMonth.month) {
        filtered.add(entry);
      }
    }

    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  List<DateTime> get availableMonths {
    final now = DateTime.now();
    DateTime start = DateTime(now.year, 1);

    for (final entry in _journalEntries) {
      final entryMonth = DateTime(entry.createdAt.year, entry.createdAt.month);
      if (entryMonth.isBefore(start)) {
        start = entryMonth;
      }
    }

    final List<DateTime> months = [];
    int year = now.year;
    int month = now.month;

    while (year > start.year || (year == start.year && month >= start.month)) {
      months.add(DateTime(year, month));
      month--;
      if (month == 0) {
        month = 12;
        year--;
      }
    }

    return months;
  }

  void selectMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    notifyListeners();
  }

  void goToCurrentMonth() {
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    notifyListeners();
  }

  @override
  void dispose() {
    _journalingService.removeListener(notifyListeners);
    super.dispose();
  }
}
