import 'package:flutter/material.dart';
import '../core/theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status.toLowerCase()) {
      case 'open':
        bgColor = AppTheme.accentBlue.withValues(alpha: 0.15);
        textColor = const Color(0xFF1E88E5);
        label = 'Open';
        break;
      case 'assigned':
        bgColor = Colors.purple.withValues(alpha: 0.15);
        textColor = Colors.purple.shade700;
        label = 'Assigned';
        break;
      case 'in_progress':
        bgColor = AppTheme.accentOrange.withValues(alpha: 0.15);
        textColor = Colors.orange.shade800;
        label = 'In Progress';
        break;
      case 'closed':
        bgColor = AppTheme.accentGreen.withValues(alpha: 0.15);
        textColor = Colors.green.shade800;
        label = 'Closed';
        break;
      default:
        bgColor = Colors.grey.withValues(alpha: 0.15);
        textColor = Colors.grey.shade700;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
