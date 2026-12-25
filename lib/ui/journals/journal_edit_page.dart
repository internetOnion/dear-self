import 'package:dear_self/services/journaling_service.dart';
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
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    final journalId = widget.journalId;
    final journal = journalId == null
        ? null
        : widget.service.getJournalById(journalId)!;
    _name = TextEditingController(text: journal?.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _isEmpty => _name.text.trim().isEmpty;

  void _save() {
    final journalId = widget.journalId;

    try {
      if (journalId != null) {
        widget.service.updateJournal(journalId, _name.text);
      } else {
        widget.service.createJournal(_name.text);
      }
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${e.message}')));
      return;
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        centerTitle: true,
        title: Text(
          widget.journalId == null ? 'New journal' : 'Rename journal',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'Save',
            onPressed: _isEmpty ? null : _save,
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
            // Rebuild so the save button follows whether there is a name.
            onChanged: (_) => setState(() {}),
            onEditingComplete: _save,
          ),
        ),
      ),
    );
  }
}
