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
            icon: const Icon(Icons.add_circle, color: Colors.black, size: 42),
          ),
          IconButton(
            onPressed: onJournalsTap,
            icon: const Icon(Icons.book, color: Colors.black, size: 28),
          ),
        ],
      ),
    );
  }
}
