import 'package:flutter/material.dart';
import '../models/route_info.dart';

class SafetyScoreCard extends StatelessWidget {
  final RouteInfo route;

  const SafetyScoreCard({super.key, required this.route});

  Color _getSafetyColor(int score) {
    if (score >= 70) return Colors.green;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  String _getSafetyMessage(int score) {
    if (score >= 70) return '✓ Safe Route';
    if (score >= 40) return '▲ Use Caution';
    return '⚠ High Risk';
  }

  @override
  Widget build(BuildContext context) {
    final color = _getSafetyColor(route.safetyScore);
    final message = _getSafetyMessage(route.safetyScore);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Text(
            'Safety Score',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${route.safetyScore}/100',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

