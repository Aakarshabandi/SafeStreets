import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/hotspot.dart';

class SafetyScoreCalculator {
  // Calculate distance between two points in meters
  static double _calculateDistance(LatLng point1, LatLng point2) {
    const double R = 6371000; // Earth radius in meters
    final double dLat = _toRadians(point2.latitude - point1.latitude);
    final double dLng = _toRadians(point2.longitude - point1.longitude);
    
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(point1.latitude)) *
            cos(_toRadians(point2.latitude)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;

  // Check if hotspot is near route (within threshold distance)
  static bool _isHotspotNearRoute(Hotspot hotspot, List<LatLng> route, double thresholdMeters) {
    for (var point in route) {
      final distance = _calculateDistance(
        LatLng(hotspot.lat, hotspot.lng),
        point,
      );
      if (distance <= thresholdMeters) {
        return true;
      }
    }
    return false;
  }

  // Calculate safety score for a route
  static int calculateSafetyScore({
    required List<LatLng> route,
    required List<Hotspot> allHotspots,
    bool isWomenSafeMode = false,
    bool isNightTime = false,
    double thresholdMeters = 100, // Hotspot affects route if within 100m
  }) {
    double baseScore = 100.0;
    double totalPenalty = 0.0;

    // Find hotspots near the route
    final nearbyHotspots = allHotspots
        .where((hotspot) => _isHotspotNearRoute(hotspot, route, thresholdMeters))
        .toList();

    for (var hotspot in nearbyHotspots) {
      double penalty = 0.0;

      if (hotspot.type == 'crime') {
        // Crime penalty: severity * 3
        penalty = hotspot.severity * 3.0;
        
        // Women Safe Mode: higher penalty for crime
        if (isWomenSafeMode) {
          penalty *= 1.5;
        }
      } else if (hotspot.type == 'lighting') {
        // Lighting penalty: severity * 2 (base)
        penalty = hotspot.severity * 2.0;
        
        // Higher penalty at night
        if (isNightTime) {
          penalty *= 2.5;
        }
        
        // Women Safe Mode: much higher penalty for lighting issues
        if (isWomenSafeMode) {
          penalty *= 2.0;
        }
      }

      totalPenalty += penalty;
    }

    // Calculate final score
    final finalScore = baseScore - totalPenalty;
    
    // Clamp between 0 and 100
    return finalScore.clamp(0.0, 100.0).round();
  }

  // Get hotspots affecting the route
  static Map<String, List<Hotspot>> getHotspotsAffectingRoute({
    required List<LatLng> route,
    required List<Hotspot> allHotspots,
    double thresholdMeters = 100,
  }) {
    final crimeHotspots = <Hotspot>[];
    final lightingIssues = <Hotspot>[];

    for (var hotspot in allHotspots) {
      if (_isHotspotNearRoute(hotspot, route, thresholdMeters)) {
        if (hotspot.type == 'crime') {
          crimeHotspots.add(hotspot);
        } else if (hotspot.type == 'lighting') {
          lightingIssues.add(hotspot);
        }
      }
    }

    return {
      'crime': crimeHotspots,
      'lighting': lightingIssues,
    };
  }
}

