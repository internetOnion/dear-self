import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/home/month_picker_page.dart';
import 'package:dear_self/ui/router.dart';
import 'package:dear_self/ui/widgets/bottom_nav_bar.dart';
import 'package:dear_self/ui/widgets/mood_icon.dart';
import 'package:dear_self/utils/date.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.service});

  final JournalingService service;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  Future<void> _open(String route) async {
    await context.push(route);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _addEntry() async {
    final mood = await context.push<Mood>(Routes.newEntry);
    if (mood == null || !mounted) return;
    await _open(Routes.writeEntry(mood));
  }

  List<Entry> get _journalEntries =>
      widget.service.getEntriesByJournalId(widget.service.currentJournal.id);

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year && _selectedMonth.month == now.month;
  }

  List<Entry> get _entriesInMonth {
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

  List<DateTime> get _availableMonths {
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

  void _selectMonth(DateTime month) {
    setState(() {
      _selectedMonth = DateTime(month.year, month.month);
    });
  }

  Future<void> _openMonthPicker() async {
    final picked = await Navigator.push<DateTime>(
      context,
      MaterialPageRoute(
        builder: (context) => MonthPickerPage(
          months: _availableMonths,
          selectedMonth: _selectedMonth,
        ),
      ),
    );

    if (picked == null || !mounted) return;
    _selectMonth(picked);
  }

  @override
  Widget build(BuildContext context) {
    final monthTitle = Date.monthYear(_selectedMonth);
    final entries = _entriesInMonth;

    Widget body;
    if (entries.isEmpty) {
      body = Center(child: Text('No entries in $monthTitle'));
    } else {
      body = Padding(
        padding: const EdgeInsets.all(20),
        child: ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, i) {
            final entry = entries[i];
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: MoodIcon(mood: entry.mood),
                title: Text(entry.title),
                subtitle: Text(entry.body),
                trailing: Text(Date.shortDate(entry.createdAt)),
                onTap: () => _open(Routes.entry(entry.id)),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: true,
        leading: IconButton(
          onPressed: _openMonthPicker,
          icon: const Icon(Icons.calendar_today),
        ),
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(monthTitle)),
        actions: [
          if (!_isCurrentMonth)
            TextButton(
              onPressed: () => _selectMonth(DateTime.now()),
              child: const Text(
                'Go to Today',
                style: TextStyle(color: Colors.black),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 80),
              child: Text(
                widget.service.currentJournal.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: BottomNavBar(
        onStatsTap: () => _open(Routes.stats),
        onAddTap: _addEntry,
        onJournalsTap: () => _open(Routes.journals),
      ),
    );
  }
}
