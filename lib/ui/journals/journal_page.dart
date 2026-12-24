import 'package:dear_self/models/journal.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/journals/journal_view_model.dart';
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
  late final JournalViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = JournalViewModel(widget.service);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _switchTo(Journal journal) {
    _viewModel.switchTo(journal);
    context.go(Routes.home);
  }

  Future<void> _delete(Journal journal) async {
    final numberOfEntries = switch (_viewModel.entryCount(journal)) {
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
    _viewModel.delete(journal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Journals'),
        actions: [
          IconButton(
            onPressed: () => context.go(Routes.newJournal),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final journals = _viewModel.journals;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: ListView.builder(
                itemCount: journals.length,
                itemBuilder: (context, i) {
                  final journal = journals[i];
                  return JournalTile(
                    name: journal.name,
                    isSelected: _viewModel.isCurrent(journal),
                    onTap: () => _switchTo(journal),
                    onEdit: () => context.go(Routes.editJournal(journal.id)),
                    onDelete: _viewModel.canDelete
                        ? () => _delete(journal)
                        : null,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
