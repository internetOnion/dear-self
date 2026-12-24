import 'package:dear_self/models/entry.dart';
import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/entry/entry_card.dart';
import 'package:dear_self/ui/entry/entry_edit_view_model.dart';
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
  late final EntryEditViewModel _viewModel;
  late final TextEditingController _title;
  late final TextEditingController _body;

  @override
  void initState() {
    super.initState();
    final entryId = widget.entryId;
    _viewModel = entryId == null
        ? EntryEditViewModel.create(widget.service, widget.mood!)
        : EntryEditViewModel.edit(widget.service, entryId);
    _title = TextEditingController(text: _viewModel.initialTitle);
    _body = TextEditingController(text: _viewModel.initialBody);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  bool get _hasTitle => _title.text.trim().isNotEmpty;

  Future<void> _changeMood() async {
    final mood = await showMoodPicker(context, selected: _viewModel.mood);

    if (mood == null || !mounted) return;
    _viewModel.changeMood(mood);
  }

  void _save() {
    final error = _viewModel.save(title: _title.text, body: _body.text);

    if (error == null) {
      context.pop();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Widget _buildCard(BuildContext context) {
    final theme = Theme.of(context);

    return EntryCard(
      date: _viewModel.createdAt,
      mood: _viewModel.mood,
      onMoodTap: _viewModel.isCreating ? null : _changeMood,
      children: [
        TextField(
          controller: _title,
          autofocus: _viewModel.isCreating,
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
          ListenableBuilder(
            listenable: _title,
            builder: (context, _) => IconButton(
              icon: const Icon(Icons.check),
              onPressed: _hasTitle ? _save : null,
            ),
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
