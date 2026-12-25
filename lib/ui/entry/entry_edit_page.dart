import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/entry/entry_card.dart';
import 'package:dear_self/ui/entry/mood/mood_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EntryEditPage extends StatefulWidget {
  const EntryEditPage.create({
    super.key,
    required this.service,
    required Mood this.mood,
  }) : entryId = null;

  const EntryEditPage.edit({
    super.key,
    required this.service,
    required String this.entryId,
  }) : mood = null;

  final JournalingService service;
  final String? entryId;
  final Mood? mood;

  @override
  State<EntryEditPage> createState() => _EntryEditPageState();
}

class _EntryEditPageState extends State<EntryEditPage> {
  late final Entry? _entry;
  late final DateTime _createdAt;
  late Mood _mood;
  late final TextEditingController _title;
  late final TextEditingController _body;

  @override
  void initState() {
    super.initState();
    final entryId = widget.entryId;
    final entry = entryId == null
        ? null
        : widget.service.getEntryById(entryId)!;
    _entry = entry;
    _createdAt = entry?.createdAt ?? DateTime.now();
    _mood = entry?.mood ?? widget.mood!;
    _title = TextEditingController(text: entry?.title);
    _body = TextEditingController(text: entry?.body);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _isCreating => _entry == null;
  bool get _hasTitle => _title.text.trim().isNotEmpty;

  Future<void> _changeMood() async {
    final mood = await showMoodPicker(context, selected: _mood);

    if (mood == null || !mounted) return;
    setState(() => _mood = mood);
  }

  void _save() {
    final entry = _entry;
    final title = _title.text.trim();
    final body = _body.text;

    try {
      if (entry != null) {
        widget.service.updateEntry(
          entry.id,
          title: title,
          body: body,
          mood: _mood,
        );
      } else {
        widget.service.createEntry(
          journalId: widget.service.currentJournal.id,
          title: title,
          body: body,
          mood: _mood,
        );
      }
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${e.message}')));
      return;
    }

    context.pop();
  }

  Widget _buildCard(BuildContext context) {
    final theme = Theme.of(context);

    return EntryCard(
      date: _createdAt,
      mood: _mood,
      onMoodTap: _isCreating ? null : _changeMood,
      children: [
        TextField(
          controller: _title,
          autofocus: _isCreating,
          onChanged: (_) => setState(() {}),
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          style: theme.textTheme.titleLarge,
          decoration: const InputDecoration(
            hintText: 'Title',
            border: InputBorder.none,
          ),
        ),
        TextField(
          controller: _body,
          minLines: 5,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          style: theme.textTheme.bodyLarge,
          decoration: const InputDecoration(
            hintText: 'Write about your day...',
            border: InputBorder.none,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _hasTitle ? _save : null,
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
