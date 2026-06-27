import 'package:flutter/material.dart';
import '../models/route_info.dart';

class SafetyInfoCard extends StatelessWidget {
  final RouteInfo route;
  final Color safetyColor;
  final String safetyMessage;
  final VoidCallback onReportDanger;
  final Function(bool) onToggleNightMode;
  final bool isNightMode;

  const SafetyInfoCard({
    super.key,
    required this.route,
    required this.safetyColor,
    required this.safetyMessage,
    required this.onReportDanger,
    required this.onToggleNightMode,
    required this.isNightMode,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Safety Score
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: safetyColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: safetyColor, width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      'Safety Score: ${route.safetyScore}/100',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: safetyColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      safetyMessage,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: safetyColor,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Route Analysis
              const Text(
                'Route Analysis:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildAnalysisItem('▲', 'Crime hotspots on route: ${route.crimeHotspots.length}'),
              _buildAnalysisItem('💡', 'Poorly lit sections: ${route.lightingIssues.length}'),
              _buildAnalysisItem('📍', 'Total risk zones: ${route.totalHotspots}'),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This is the safest available route considering crime data and lighting conditions.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Danger Zones
              const Text(
                '▲ Danger Zones Detected:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildZoneItem('●', Colors.red, '${route.crimeHotspots.where((h) => h.severity >= 4).length} High-risk crime areas'),
              _buildZoneItem('●', Colors.orange, '${route.crimeHotspots.where((h) => h.severity == 3).length} Medium-risk crime areas'),
              _buildZoneItem('●', Colors.yellow, '${route.lightingIssues.length} Poorly lit areas'),
              _buildZoneItem('📍', Colors.red, '${route.crimeHotspots.length} Crime hotspots'),
              _buildZoneItem('📍', Colors.orange, '${route.lightingIssues.length} Lighting issues'),

              const SizedBox(height: 20),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onReportDanger,
                      icon: const Icon(Icons.warning),
                      label: const Text('Report Unsafe Area'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Switch(
                    value: isNightMode,
                    onChanged: onToggleNightMode,
                  ),
                  const Text('Night Mode'),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalysisItem(String icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildZoneItem(String icon, Color color, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(icon, style: TextStyle(fontSize: 16, color: color)),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

