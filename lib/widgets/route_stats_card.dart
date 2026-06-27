import 'package:flutter/material.dart';
import '../models/route_info.dart';

class RouteStatsCard extends StatelessWidget {
  final RouteInfo route;

  const RouteStatsCard({super.key, required this.route});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Route Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildStatRow(Icons.straighten, 'Distance', route.formattedDistance),
            const SizedBox(height: 8),
            _buildStatRow(Icons.access_time, 'Duration', route.formattedDuration),
            const SizedBox(height: 8),
            _buildStatRow(Icons.warning, 'Crime Hotspots', '${route.crimeHotspots.length}'),
            const SizedBox(height: 8),
            _buildStatRow(Icons.lightbulb_outline, 'Lighting Issues', '${route.lightingIssues.length}'),
            const SizedBox(height: 8),
            _buildStatRow(Icons.location_on, 'Total Risk Zones', '${route.totalHotspots}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(color: Colors.grey[700]),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

