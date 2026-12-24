import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final VoidCallback onStatsTap;
  final VoidCallback onAddTap;
  final VoidCallback onJournalsTap;

  const BottomNavBar({
    super.key,
    required this.onStatsTap,
    required this.onAddTap,
    required this.onJournalsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            onPressed: onStatsTap,
            icon: const Icon(Icons.bar_chart, color: Colors.black, size: 28),
          ),
          IconButton(
            onPressed: onAddTap,
            tooltip: 'New entry',
            icon: Image.asset(
              'assets/icons/add_entry.png',
              width: 56,
              height: 56,
              excludeFromSemantics: true,
            ),
          ),
          IconButton(
            onPressed: onJournalsTap,
            tooltip: 'Journals',
            icon: const Icon(Icons.book, color: Colors.black, size: 28),
          ),
        ],
      ),
    );
  }
}
