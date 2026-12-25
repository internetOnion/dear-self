import 'package:dear_self/models/journal.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/router.dart';
import 'package:dear_self/ui/widgets/confirm_delete_dialog.dart';
import 'package:dear_self/ui/widgets/journal_tile.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key, required this.service});

  final JournalingService service;

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  Future<void> _open(String route) async {
    await context.push(route);
    if (!mounted) return;
    setState(() {});
  }

  void _switchTo(Journal journal) {
    widget.service.switchJournal(journal.id);
    context.pop();
  }

  Future<void> _delete(Journal journal) async {
    final entries = widget.service.getEntriesByJournalId(journal.id);
    final numberOfEntries = switch (entries.length) {
      0 => '',
      1 => 'Its 1 entry will be deleted too. ',
      final count => 'Its $count entries will be deleted too. ',
    };
    final confirmed = await confirmDelete(
      context,
      title: 'Delete "${journal.name}"?',
      message: "${numberOfEntries}This can't be undone.",
    );

    if (!confirmed || !mounted) return;
    setState(() => widget.service.deleteJournal(journal.id));
  }

  @override
  Widget build(BuildContext context) {
    final journals = widget.service.getAllJournals();
    final currentJournalId = widget.service.currentJournal.id;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Journals'),
        actions: [
          IconButton(
            onPressed: () => _open(Routes.newJournal),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView.builder(
            itemCount: journals.length,
            itemBuilder: (context, i) {
              final journal = journals[i];
              return JournalTile(
                name: journal.name,
                isSelected: journal.id == currentJournalId,
                onTap: () => _switchTo(journal),
                onEdit: () => _open(Routes.editJournal(journal.id)),
                onDelete: journals.length > 1 ? () => _delete(journal) : null,
              );
            },
          ),
        ),
      ),
    );
  }
}
