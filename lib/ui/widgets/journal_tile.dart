import 'package:flutter/material.dart';

class JournalTile extends StatelessWidget {
  final String name;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  /// Null when the journal can't be deleted.
  final VoidCallback? onDelete;

  const JournalTile({
    super.key,
    required this.name,
    required this.isSelected,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: ListTile(
        onTap: onTap,
        selected: isSelected,
        leading: Icon(
          isSelected ? Icons.check_circle : Icons.circle_outlined,
          color: Colors.black,
        ),
        title: Text(name, style: const TextStyle(color: Colors.black)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onEdit,
              tooltip: 'Rename',
              color: Colors.black,
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'Delete',
              color: Colors.black,
              icon: const Icon(Icons.delete),
            ),
          ],
        ),
      ),
    );
  }
}
