import 'package:flutter/material.dart';

/// Displays daily somatic recovery check-ins (energy and soreness).
class RecoveryScreen extends StatelessWidget {
  const RecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recovery',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          Text('Daily energy and soreness check-ins will appear here.'),
        ],
      ),
    );
  }
}
