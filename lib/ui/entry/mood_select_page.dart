import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MoodSelectPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood Select Page')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.go('/new/edit'),
          child: const Text('Go to edit'),
        ),
      ),
    );
  }
}
