import 'package:flutter/material.dart';

class AppTopBar extends StatelessWidget {
  final String title;
  final Widget? left;
  final Widget? right;

  const AppTopBar({
    super.key,
    required this.title,
    this.left,
    this.right,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          left ?? const SizedBox(width: 40),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          right ?? const SizedBox(width: 40),
        ],
      ),
    );
  }
}
