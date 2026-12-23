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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(
              title: 'Dear Self',
              left: CalendarIconButton(onPressed: () {}),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) {
                  final entries = _viewModel.entries;
                  return ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, i) {
                      final entry = entries[i];
                      return ListTile(
                        leading: MoodIcon(mood: entry.mood),
                        title: Text(
                          entry.title,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          entry.body,
                          style: const TextStyle(color: Colors.black),
                        ),
                        onTap: () => context.go(Routes.entry(entry.id)),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        onStatsTap: () {},
        onAddTap: () => context.go(Routes.newEntry),
        onJournalsTap: () {},
      ),
    );
  }
}
