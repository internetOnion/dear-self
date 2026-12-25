import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/entry/entry_card.dart';
import 'package:dear_self/ui/router.dart';
import 'package:dear_self/ui/widgets/confirm_delete_dialog.dart';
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
  late Entry _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.service.getEntryById(widget.entryId)!;
  }

  Future<void> _edit() async {
    await context.push(Routes.editEntry(widget.entryId));
    if (!mounted) return;
    setState(() {
      _entry = widget.service.getEntryById(widget.entryId)!;
    });
  }

  void _onMenuSelected(_MenuAction action) {
    switch (action) {
      case _MenuAction.edit:
        _edit();
      case _MenuAction.delete:
        _confirmDelete();
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete this entry?',
      message: "This can't be undone.",
    );

    if (!confirmed || !mounted) return;
    widget.service.deleteEntry(widget.entryId);
    context.pop();
  }

  Widget _buildCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return EntryCard(
      date: _entry.createdAt,
      mood: _entry.mood,
      children: [
        const SizedBox(height: 12),
        Text(
          _entry.title,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge,
        ),
        if (_entry.body.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(_entry.body, style: textTheme.bodyLarge),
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
          child: _buildCard(context),
        ),
      ),
    );
  }
}
