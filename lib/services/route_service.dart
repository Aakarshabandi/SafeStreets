import 'dart:math';
import '../models/route_data.dart';

class RouteService {
  // Calculate distance between two points (Haversine formula)
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double R = 6371; // Earth's radius in km
    final double dLat = (lat2 - lat1) * pi / 180;
    final double dLng = (lng2 - lng1) * pi / 180;
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
        sin(dLng / 2) * sin(dLng / 2);
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  // Check if point is near a danger zone
  Map<String, dynamic> checkDangerZone(
    double lat,
    double lng,
    List<Map<String, dynamic>> crimeData,
    List<Map<String, dynamic>> userReports,
    List<Map<String, dynamic>> poorlyLitAreas,
    List<Map<String, dynamic>> accidentZones,
    double radius,
  ) {
    int crimeCount = 0;
    String riskLevel = 'low';
    bool isPoorlyLit = false;
    bool hasAccidentRisk = false;
    int userReportCount = 0;

    // Check crime data
    for (var crime in crimeData) {
      final crimeLat = (crime['lat'] as num).toDouble();
      final crimeLng = (crime['lng'] as num).toDouble();
      final dist = calculateDistance(lat, lng, crimeLat, crimeLng);
      if (dist <= radius) {
        final count = crime['crimeCount'];
        crimeCount += count is int ? count : (count as num?)?.toInt() ?? 0;
        final crimeRisk = crime['riskLevel'] ?? 'low';
        if (crimeRisk == 'high') {
          riskLevel = 'high';
        } else if (crimeRisk == 'medium' && riskLevel != 'high') {
          riskLevel = 'medium';
        }
      }
    }

    // Check poorly lit areas
    for (var area in poorlyLitAreas) {
      final areaLat = (area['lat'] as num).toDouble();
      final areaLng = (area['lng'] as num).toDouble();
      final dist = calculateDistance(lat, lng, areaLat, areaLng);
      if (dist <= radius) {
        isPoorlyLit = true;
      }
    }

    // Check accident zones
    for (var zone in accidentZones) {
      final zoneLat = (zone['lat'] as num).toDouble();
      final zoneLng = (zone['lng'] as num).toDouble();
      final dist = calculateDistance(lat, lng, zoneLat, zoneLng);
      if (dist <= radius) {
        hasAccidentRisk = true;
      }
    }

    // Check user reports
    for (var report in userReports) {
      final reportLat = (report['lat'] as num).toDouble();
      final reportLng = (report['lng'] as num).toDouble();
      final dist = calculateDistance(lat, lng, reportLat, reportLng);
      if (dist <= radius) {
        userReportCount++;
      }
    }

    return {
      'crimeCount': crimeCount,
      'riskLevel': riskLevel,
      'isPoorlyLit': isPoorlyLit,
      'hasAccidentRisk': hasAccidentRisk,
      'userReportCount': userReportCount,
    };
  }

  // Calculate safety score for a route
  SafetyMetrics calculateSafetyScore(
    List<Map<String, double>> route,
    List<Map<String, dynamic>> crimeData,
    List<Map<String, dynamic>> userReports,
    List<Map<String, dynamic>> poorlyLitAreas,
    List<Map<String, dynamic>> accidentZones,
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
        point['lat']!,
        point['lng']!,
        crimeData,
        userReports,
        poorlyLitAreas,
        accidentZones,
        0.3,
      );

      totalCrimeCount += danger['crimeCount'] as int;
      if (danger['isPoorlyLit'] as bool) {
        poorlyLitCount++;
        lightingIssues++;
      }
      if (danger['hasAccidentRisk'] as bool) accidentRiskCount++;
      userReportCount += danger['userReportCount'] as int;

      final risk = danger['riskLevel'] as String;
      if (risk == 'high') {
        highRiskZones++;
        crimeHotspots++;
      } else if (risk == 'medium') {
        mediumRiskZones++;
      }
    }

    // Calculate base score (100 is perfect)
    double score = 100.0;

    // Penalties
    score -= totalCrimeCount * 0.5;
    score -= poorlyLitCount * (isNight ? 8.0 : 3.0);
    score -= accidentRiskCount * 2.0;
    score -= userReportCount * 3.0;
    score -= highRiskZones * 5.0;
    score -= mediumRiskZones * 2.0;

    // Night time additional penalties
    if (isNight) {
      score -= poorlyLitCount * 5.0;
    }

    score = score.clamp(0, 100).roundToDouble();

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

  // Generate route with waypoints (simplified - in production use Google Directions API)
  List<Map<String, double>> generateRoute(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    // Create a realistic curved route using Bezier curve
    const steps = 40;
    final route = <Map<String, double>>[];

    // Calculate midpoint with offset for curve
    final midLat = (startLat + endLat) / 2;
    final midLng = (startLng + endLng) / 2;

    // Add perpendicular offset for curve
    final dx = endLng - startLng;
    final dy = endLat - startLat;
    final perpX = -dy * 0.3;
    final perpY = dx * 0.3;

    final controlLat = midLat + perpY;
    final controlLng = midLng + perpX;

    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      // Quadratic Bezier curve
      final lat = (1 - t) * (1 - t) * startLat +
          2 * (1 - t) * t * controlLat +
          t * t * endLat;
      final lng = (1 - t) * (1 - t) * startLng +
          2 * (1 - t) * t * controlLng +
          t * t * endLng;

      final variation = 0.003;
      route.add({
        'lat': lat + (Random().nextDouble() - 0.5) * variation,
        'lng': lng + (Random().nextDouble() - 0.5) * variation,
      });
    }

    return route;
  }

  // Get danger zones along route
  List<DangerZone> getDangerZones(
    List<Map<String, double>> route,
    List<Map<String, dynamic>> crimeData,
    List<Map<String, dynamic>> poorlyLitAreas,
  ) {
    final dangerZones = <DangerZone>[];
    final samplePoints = route.length > 50
        ? List.generate(50, (i) => route[(i * route.length ~/ 50)])
        : route;

    for (var point in samplePoints) {
      for (var crime in crimeData) {
        final crimeLat = (crime['lat'] as num).toDouble();
        final crimeLng = (crime['lng'] as num).toDouble();
        final dist = calculateDistance(
          point['lat']!,
          point['lng']!,
          crimeLat,
          crimeLng,
        );
        if (dist < 0.3) {
          final risk = crime['riskLevel'] ?? 'low';
          if (risk == 'high' || risk == 'medium') {
            dangerZones.add(DangerZone(
              lat: point['lat']!,
              lng: point['lng']!,
              risk: risk,
              type: 'crime',
            ));
            break;
          }
        }
      }
    }

    return dangerZones;
  }

  // Main route calculation
  Future<RouteData> calculateSafeRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    required List<Map<String, dynamic>> crimeData,
    required List<Map<String, dynamic>> userReports,
    required List<Map<String, dynamic>> poorlyLitAreas,
    required List<Map<String, dynamic>> accidentZones,
    required bool isNight,
  }) async {
    // Generate route
    final route = generateRoute(startLat, startLng, endLat, endLng);

    // Calculate safety metrics
    final safetyMetrics = calculateSafetyScore(
      route,
      crimeData,
      userReports,
      poorlyLitAreas,
      accidentZones,
      isNight,
    );

    // Get danger zones
    final dangerZones = getDangerZones(route, crimeData, poorlyLitAreas);

    // Get crime hotspots
    final crimeHotspots = <Map<String, double>>[];
    for (var point in route) {
      for (var crime in crimeData) {
        final crimeLat = (crime['lat'] as num).toDouble();
        final crimeLng = (crime['lng'] as num).toDouble();
        final dist = calculateDistance(
          point['lat']!,
          point['lng']!,
          crimeLat,
          crimeLng,
        );
        if (dist < 0.3 && (crime['riskLevel'] == 'high')) {
          crimeHotspots.add({'lat': point['lat']!, 'lng': point['lng']!});
          break;
        }
      }
    }

    // Get lighting issues
    final lightingIssues = <Map<String, double>>[];
    for (var point in route) {
      for (var area in poorlyLitAreas) {
        final areaLat = (area['lat'] as num).toDouble();
        final areaLng = (area['lng'] as num).toDouble();
        final dist = calculateDistance(
          point['lat']!,
          point['lng']!,
          areaLat,
          areaLng,
        );
        if (dist < 0.3) {
          lightingIssues.add({'lat': point['lat']!, 'lng': point['lng']!});
          break;
        }
      }
    }

    return RouteData(
      route: route,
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
