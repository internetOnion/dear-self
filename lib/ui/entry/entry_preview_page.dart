import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/entry/entry_card.dart';
import 'package:dear_self/ui/entry/entry_preview_view_model.dart';
import 'package:dear_self/ui/router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum _MenuAction { edit, delete }

class EntryPreviewPage extends StatefulWidget {
  const EntryPreviewPage({
    super.key,
    required this.service,
    required this.entryId,
  });

  final JournalingService service;
  final String entryId;

  @override
  State<EntryPreviewPage> createState() => _EntryPreviewPageState();
}

class _EntryPreviewPageState extends State<EntryPreviewPage> {
  late final EntryPreviewViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EntryPreviewViewModel(widget.service, widget.entryId);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _onMenuSelected(_MenuAction action) {
    switch (action) {
      case _MenuAction.edit:
        context.go(Routes.editEntry(widget.entryId));
      case _MenuAction.delete:
        _confirmDelete();
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: const Text("This can't be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    _viewModel.delete();
    context.go(Routes.home);
  }

  Widget _buildCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final entry = _viewModel.entry;

    return EntryCard(
      date: entry.createdAt,
      mood: entry.mood,
      children: [
        const SizedBox(height: 12),
        if (entry.title.isNotEmpty)
          Text(
            entry.title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
        if (entry.body.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(entry.body, style: textTheme.bodyLarge),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<_MenuAction>(
            icon: const Icon(Icons.more_horiz),
            onSelected: _onMenuSelected,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: _MenuAction.edit,
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Edit'),
                ),
              ),
              PopupMenuItem(
                value: _MenuAction.delete,
                child: ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Delete'),
                  iconColor: errorColor,
                  textColor: errorColor,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) => _buildCard(context),
          ),
        ),
      ),
    );
  }
}
