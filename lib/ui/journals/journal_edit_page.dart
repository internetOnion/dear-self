import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/journals/journal_edit_view_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class JournalEditPage extends StatefulWidget {
  const JournalEditPage.create({super.key, required this.service})
    : journalId = null;

  const JournalEditPage.edit({
    super.key,
    required this.service,
    required String this.journalId,
  });

  final JournalingService service;
  final String? journalId;

  @override
  State<JournalEditPage> createState() => _JournalEditPageState();
}

class _JournalEditPageState extends State<JournalEditPage> {
  late final JournalEditViewModel _viewModel;
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    final journalId = widget.journalId;
    _viewModel = journalId == null
        ? JournalEditViewModel.create(widget.service)
        : JournalEditViewModel.edit(widget.service, journalId);
    _name = TextEditingController(text: _viewModel.initialName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _isEmpty => _name.text.trim().isEmpty;

  void _save() {
    final error = _viewModel.save(_name.text);

    if (error == null) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        centerTitle: true,
        title: Text(_viewModel.isCreating ? 'New journal' : 'Rename journal'),
        actions: [
          ListenableBuilder(
            listenable: _name,
            builder: (context, _) => IconButton(
              icon: const Icon(Icons.check),
              tooltip: 'Save',
              onPressed: _isEmpty ? null : _save,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Journal name'),
            onEditingComplete: _save,
          ),
        ),
      ),
    );
  }
}
