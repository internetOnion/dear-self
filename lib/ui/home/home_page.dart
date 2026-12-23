import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/home/home_view_model.dart';
import 'package:dear_self/ui/router.dart';
import 'package:dear_self/ui/widgets/app_top_bar.dart';
import 'package:dear_self/ui/widgets/bottom_nav_bar.dart';
import 'package:dear_self/ui/widgets/calendar_icon_button.dart';
import 'package:dear_self/ui/widgets/mood_icon.dart';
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

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthTitle = '${_months[now.month - 1]} ${now.year}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(
              title: monthTitle,
              left: CalendarIconButton(onPressed: () {}),
            ),
            const Divider(color: Colors.black, height: 1),
            Expanded(
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  final entries = _viewModel.entries;

                  if (entries.isEmpty) {
                    return const Center(
                      child: Text(
                        'No entries yet',
                        style: TextStyle(fontSize: 16, color: Colors.black),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: entries.length,
                    itemBuilder: (context, i) {
                      final entry = entries[i];
                      return Card(
                        color: Colors.white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Colors.black, width: 1),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: MoodIcon(mood: entry.mood, size: 32),
                          title: Text(
                            entry.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            entry.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.black),
                          ),
                          trailing: Text(
                            _formatDate(entry.createdAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black,
                            ),
                          ),
                          onTap: () => context.go(Routes.entry(entry.id)),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(color: Colors.black, height: 1),
          BottomNavBar(
            onStatsTap: () {},
            onAddTap: () => context.go(Routes.newEntry),
            onJournalsTap: () {},
          ),
        ],
      ),
    );
  }
}
