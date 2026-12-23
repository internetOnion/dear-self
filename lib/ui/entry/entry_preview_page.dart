import 'package:flutter/material.dart';

class EntryPreviewPage extends StatelessWidget {
  const EntryPreviewPage({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Entry')));
  }
}
