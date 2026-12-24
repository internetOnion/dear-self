import 'package:dear_self/models/entry.dart';
import 'package:flutter/material.dart';

class EntryEditPage extends StatelessWidget {
  const EntryEditPage.create({super.key, required this.mood}) : entryId = null;
  const EntryEditPage.edit({super.key, required this.entryId}) : mood = null;

  final String? entryId;
  final Mood? mood;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('Entry Edit Page'),
      ),
      body: Center(child: Text('edit')),
    );
  }
}
