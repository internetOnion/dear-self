import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/home/home_view_model.dart';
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
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel(widget.service);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openMonthPicker() async {
    final picked = await Navigator.push<DateTime>(
      context,
      MaterialPageRoute(
        builder: (context) => MonthPickerPage(
          months: _viewModel.availableMonths,
          selectedMonth: _viewModel.selectedMonth,
        ),
      ),
    );

    if (picked != null) {
      _viewModel.selectMonth(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final monthTitle = Date.monthYear(_viewModel.selectedMonth);
        final entries = _viewModel.entries;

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
                    onTap: () => context.go(Routes.entry(entry.id)),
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
              if (!_viewModel.isCurrentMonth)
                TextButton(
                  onPressed: _viewModel.goToCurrentMonth,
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
                    _viewModel.journalName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          body: body,
          bottomNavigationBar: BottomNavBar(
            onStatsTap: () => context.go(Routes.stats),
            onAddTap: () => context.go(Routes.newEntry),
            onJournalsTap: () => context.go(Routes.journals),
          ),
        );
      },
    );
  }
}
