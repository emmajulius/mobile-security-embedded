import 'package:flutter/material.dart';

class SensorCard extends StatelessWidget {
  final String title;
  final bool isActive;

  SensorCard({required this.title, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isActive ? Colors.red[100] : Colors.green[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isActive ? Colors.red : Colors.green, width: 2),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Icon(isActive ? Icons.warning : Icons.check_circle, size: 40, color: isActive ? Colors.red : Colors.green),
        ],
      ),
    );
  }
}
