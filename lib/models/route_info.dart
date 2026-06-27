import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'hotspot.dart';

class RouteInfo {
  final List<LatLng> polyline;
  final int safetyScore; // 0-100
  final double distance; // in meters
  final int duration; // in seconds
  final List<Hotspot> crimeHotspots;
  final List<Hotspot> lightingIssues;
  final int totalHotspots;
  final String? encodedPolyline;
  final LatLng startLocation;
  final LatLng endLocation;

  RouteInfo({
    required this.polyline,
    required this.safetyScore,
    required this.distance,
    required this.duration,
    required this.crimeHotspots,
    required this.lightingIssues,
    required this.totalHotspots,
    this.encodedPolyline,
    required this.startLocation,
    required this.endLocation,
  });

  // Get all hotspots combined
  List<Hotspot> get allHotspots => [...crimeHotspots, ...lightingIssues];

  // Get formatted distance string
  String get formattedDistance {
    if (distance < 1000) {
      return '${distance.toStringAsFixed(0)} m';
    }
    return '${(distance / 1000).toStringAsFixed(2)} km';
  }

  // Get formatted duration string
  String get formattedDuration {
    if (duration < 60) {
      return '$duration sec';
    }
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    if (minutes < 60) {
      return seconds > 0 ? '$minutes min $seconds sec' : '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return mins > 0 ? '$hours hr $mins min' : '$hours hr';
  }

  // Get route analysis text
  String get routeAnalysis {
    final parts = <String>[];
    
    if (crimeHotspots.isNotEmpty) {
      final highRisk = crimeHotspots.where((h) => h.severity >= 4).length;
      final mediumRisk = crimeHotspots.where((h) => h.severity == 3).length;
      
      if (highRisk > 0) {
        parts.add('$highRisk high-risk crime zone${highRisk > 1 ? 's' : ''}');
      }
      if (mediumRisk > 0) {
        parts.add('$mediumRisk medium-risk zone${mediumRisk > 1 ? 's' : ''}');
      }
    }
    
    if (lightingIssues.isNotEmpty) {
      parts.add('${lightingIssues.length} poorly lit section${lightingIssues.length > 1 ? 's' : ''}');
    }
    
    if (parts.isEmpty) {
      return 'Route is relatively safe with minimal risk zones.';
    }
    
    return 'Route passes through ${parts.join(', ')}.';
  }
}

