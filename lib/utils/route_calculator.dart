import 'dart:math';
import '../models/route_model.dart';

class RouteCalculator {
  static double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371; // Earth's radius in km
    final dLat = (lat2 - lat1) * pi / 180;
    final dLng = (lng2 - lng1) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
        sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static Map<String, dynamic> checkDangerZone({
    required double lat,
    required double lng,
    required List<Map<String, dynamic>> crimeData,
    required List<Map<String, dynamic>> poorlyLitAreas,
    required List<Map<String, dynamic>> userReports,
    double radius = 0.5,
  }) {
    int crimeCount = 0;
    String riskLevel = 'low';
    bool isPoorlyLit = false;
    int userReportCount = 0;

    // Check crime data
    for (var data in crimeData) {
      final cLat = (data['lat'] as num).toDouble();
      final cLng = (data['lng'] as num).toDouble();
      final dist = calculateDistance(lat, lng, cLat, cLng);
      if (dist <= radius) {
        final count = data['crimeCount'];
        crimeCount += count is int ? count : (count as num?)?.toInt() ?? 0;
        final risk = data['riskLevel'] as String? ?? 'low';
        if (risk == 'high') {
          riskLevel = 'high';
        } else if (risk == 'medium' && riskLevel != 'high') {
          riskLevel = 'medium';
        }
      }
    }

    // Check poorly lit areas
    for (var area in poorlyLitAreas) {
      final aLat = (area['lat'] as num).toDouble();
      final aLng = (area['lng'] as num).toDouble();
      final dist = calculateDistance(lat, lng, aLat, aLng);
      if (dist <= radius) {
        isPoorlyLit = true;
      }
    }

    // Check user reports
    for (var report in userReports) {
      final rLat = (report['lat'] as num).toDouble();
      final rLng = (report['lng'] as num).toDouble();
      final dist = calculateDistance(lat, lng, rLat, rLng);
      if (dist <= radius) {
        userReportCount++;
      }
    }

    return {
      'crimeCount': crimeCount,
      'riskLevel': riskLevel,
      'isPoorlyLit': isPoorlyLit,
      'userReportCount': userReportCount,
    };
  }

  static SafetyMetrics calculateSafetyScore(
    List<Map<String, double>> route,
    List<Map<String, dynamic>> crimeData,
    List<Map<String, dynamic>> poorlyLitAreas,
    List<Map<String, dynamic>> userReports,
    bool isNight,
  ) {
    int totalCrimeCount = 0;
    int poorlyLitCount = 0;
    int accidentRiskCount = 0;
    int userReportCount = 0;
    int highRiskZones = 0;
    int mediumRiskZones = 0;
    int crimeHotspots = 0;
    int lightingIssues = 0;

    // Sample points along the route
    final samplePoints = route.length > 20
        ? List.generate(20, (i) => route[(i * route.length ~/ 20)])
        : route;

    for (var point in samplePoints) {
      final danger = checkDangerZone(
        lat: point['lat']!,
        lng: point['lng']!,
        crimeData: crimeData,
        poorlyLitAreas: poorlyLitAreas,
        userReports: userReports,
        radius: 0.3,
      );

      totalCrimeCount += danger['crimeCount'] as int;
      if (danger['isPoorlyLit'] as bool) {
        poorlyLitCount++;
        lightingIssues++;
      }
      userReportCount += danger['userReportCount'] as int;

      final risk = danger['riskLevel'] as String;
      if (risk == 'high') {
        highRiskZones++;
        crimeHotspots++;
      } else if (risk == 'medium') {
        mediumRiskZones++;
      }
    }

    // Calculate base score
    double score = 100.0;
    score -= totalCrimeCount * 0.5;
    score -= poorlyLitCount * (isNight ? 8.0 : 3.0);
    score -= accidentRiskCount * 2.0;
    score -= userReportCount * 3.0;
    score -= highRiskZones * 5.0;
    score -= mediumRiskZones * 2.0;

    if (isNight) {
      score -= poorlyLitCount * 5.0;
    }

    score = score.clamp(0.0, 100.0);

    return SafetyMetrics(
      score: score.round(),
      totalCrimeCount: totalCrimeCount,
      poorlyLitCount: poorlyLitCount,
      accidentRiskCount: accidentRiskCount,
      userReportCount: userReportCount,
      highRiskZones: highRiskZones,
      mediumRiskZones: mediumRiskZones,
      crimeHotspots: crimeHotspots,
      lightingIssues: lightingIssues,
    );
  }

  static List<Map<String, double>> generateRoute(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    const steps = 40;
    final route = <Map<String, double>>[];

    final midLat = (startLat + endLat) / 2;
    final midLng = (startLng + endLng) / 2;

    final dx = endLng - startLng;
    final dy = endLat - startLat;
    final perpX = -dy * 0.3;
    final perpY = dx * 0.3;

    final controlLat = midLat + perpY;
    final controlLng = midLng + perpX;

    final random = Random();

    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final lat = (1 - t) * (1 - t) * startLat +
          2 * (1 - t) * t * controlLat +
          t * t * endLat;
      final lng = (1 - t) * (1 - t) * startLng +
          2 * (1 - t) * t * controlLng +
          t * t * endLng;

      final variation = 0.003;
      route.add({
        'lat': lat + (random.nextDouble() - 0.5) * variation,
        'lng': lng + (random.nextDouble() - 0.5) * variation,
      });
    }

    return route;
  }

  static Future<RouteModel> calculateRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    required List<Map<String, dynamic>> crimeData,
    required List<Map<String, dynamic>> poorlyLitAreas,
    required List<Map<String, dynamic>> userReports,
    required bool isNight,
  }) async {
    // Generate route
    final routePoints = generateRoute(startLat, startLng, endLat, endLng);

    // Calculate safety metrics
    final safetyMetrics = calculateSafetyScore(
      routePoints,
      crimeData,
      poorlyLitAreas,
      userReports,
      isNight,
    );

    // Get danger zones
    final dangerZones = <DangerZone>[];
    final crimeHotspots = <Map<String, double>>[];
    final lightingIssues = <Map<String, double>>[];

    final samplePoints = routePoints.length > 50
        ? List.generate(50, (i) => routePoints[(i * routePoints.length ~/ 50)])
        : routePoints;

    for (var point in samplePoints) {
      final danger = checkDangerZone(
        lat: point['lat']!,
        lng: point['lng']!,
        crimeData: crimeData,
        poorlyLitAreas: poorlyLitAreas,
        userReports: userReports,
        radius: 0.3,
      );

      final risk = danger['riskLevel'] as String;
      if (risk == 'high') {
        crimeHotspots.add({'lat': point['lat']!, 'lng': point['lng']!});
        dangerZones.add(DangerZone(
          lat: point['lat']!,
          lng: point['lng']!,
          risk: 'high',
          type: 'crime',
        ));
      } else if (risk == 'medium') {
        dangerZones.add(DangerZone(
          lat: point['lat']!,
          lng: point['lng']!,
          risk: 'medium',
          type: 'crime',
        ));
      }

      if (danger['isPoorlyLit'] as bool) {
        lightingIssues.add({'lat': point['lat']!, 'lng': point['lng']!});
      }
    }

    return RouteModel(
      routePoints: routePoints,
      startLat: startLat,
      startLng: startLng,
      endLat: endLat,
      endLng: endLng,
      safetyMetrics: safetyMetrics,
      dangerZones: dangerZones,
      crimeHotspots: crimeHotspots,
      lightingIssues: lightingIssues,
    );
  }
}
