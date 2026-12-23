import 'package:dear_self/utils/date.dart';
import 'package:flutter/material.dart';

class MonthPickerPage extends StatelessWidget {
  final List<DateTime> months;
  final DateTime selectedMonth;

  const MonthPickerPage({
    super.key,
    required this.months,
    required this.selectedMonth,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: true,
        title: const Text(
          'Select Month',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
        ),
      ),
      body: ListView.builder(
        itemCount: months.length,
        itemBuilder: (context, i) {
          final date = months[i];
          final isSelected =
              date.year == selectedMonth.year &&
              date.month == selectedMonth.month;

          return ListTile(
            title: Text(
              Date.monthYear(date),
              style: const TextStyle(color: Colors.black, fontSize: 16),
            ),
            trailing: isSelected
                ? const Icon(Icons.check, color: Colors.black)
                : null,
            onTap: () => Navigator.pop(context, date),
          );
        },
      ),
    );
  }
}
