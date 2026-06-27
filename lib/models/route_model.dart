class RouteModel {
  final List<Map<String, double>> routePoints;
  final double startLat;
  final double startLng;
  final double endLat;
  final double endLng;
  final SafetyMetrics safetyMetrics;
  final List<DangerZone> dangerZones;
  final List<Map<String, double>> crimeHotspots;
  final List<Map<String, double>> lightingIssues;

  RouteModel({
    required this.routePoints,
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    required this.safetyMetrics,
    required this.dangerZones,
    required this.crimeHotspots,
    required this.lightingIssues,
  });
}

class SafetyMetrics {
  final int score;
  final int totalCrimeCount;
  final int poorlyLitCount;
  final int accidentRiskCount;
  final int userReportCount;
  final int highRiskZones;
  final int mediumRiskZones;
  final int crimeHotspots;
  final int lightingIssues;

  SafetyMetrics({
    required this.score,
    required this.totalCrimeCount,
    required this.poorlyLitCount,
    required this.accidentRiskCount,
    required this.userReportCount,
    required this.highRiskZones,
    required this.mediumRiskZones,
    required this.crimeHotspots,
    required this.lightingIssues,
  });
}

class DangerZone {
  final double lat;
  final double lng;
  final String risk; // 'high' or 'medium'
  final String type; // 'crime' or 'lighting'

  DangerZone({
    required this.lat,
    required this.lng,
    required this.risk,
    this.type = 'crime',
  });
}

