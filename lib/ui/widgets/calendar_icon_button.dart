import 'package:flutter/material.dart';

class CalendarIconButton extends StatelessWidget {
  final VoidCallback onPressed;

  const CalendarIconButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.calendar_today, color: Colors.black),
    );
  }
}
