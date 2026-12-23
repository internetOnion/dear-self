import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/home/home_view_model.dart';
import 'package:dear_self/ui/router.dart';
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dear Self')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final entries = _viewModel.entries;
          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(entries[i].title),
              onTap: () => context.go(Routes.entry(entries[i].id)),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go(Routes.newEntry),
        child: const Icon(Icons.add),
      ),
    );
  }
}
