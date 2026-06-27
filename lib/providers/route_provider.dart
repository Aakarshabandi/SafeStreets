import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/route_info.dart';
import '../models/hotspot.dart';
import '../services/maps_service.dart';
import '../services/firestore_service.dart';
import '../utils/safety_score_calculator.dart';

class RouteProvider with ChangeNotifier {
  final MapsService _mapsService = MapsService();
  final FirestoreService _firestoreService = FirestoreService();

  // State
  RouteInfo? _currentRoute;
  bool _isLoading = false;
  String? _errorMessage;
  List<Hotspot> _allHotspots = [];
  bool _isWomenSafeMode = false;
  bool _isNightTime = false;
  LatLng? _currentUserLocation;

  // Getters
  RouteInfo? get currentRoute => _currentRoute;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Hotspot> get allHotspots => _allHotspots;
  bool get isWomenSafeMode => _isWomenSafeMode;
  bool get isNightTime => _isNightTime;
  LatLng? get currentUserLocation => _currentUserLocation;

  // Initialize and listen to Firestore
  void initialize() {
    _firestoreService.getCrimeHotspots().listen((crimeHotspots) {
      _firestoreService.getLightingIssues().listen((lightingIssues) {
        _allHotspots = [...crimeHotspots, ...lightingIssues];
        _recalculateRouteIfExists();
        notifyListeners();
      });
    });
  }

  // Find safe route
  Future<void> findSafeRoute({
    required String startAddress,
    required String destinationAddress,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Geocode addresses
      final startLocation = await _geocodeAddress(startAddress);
      final endLocation = await _geocodeAddress(destinationAddress);

      if (startLocation == null || endLocation == null) {
        _errorMessage = 'Could not find locations. Please try again.';
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Get route from Maps API
      final routeData = await _mapsService.getRoute(
        origin: startLocation,
        destination: endLocation,
      );

      List<LatLng> polyline;
      double distance;
      int duration;
      LatLng startLoc;
      LatLng endLoc;

      if (routeData != null) {
        polyline = routeData['polyline'] as List<LatLng>;
        distance = (routeData['distance'] as num).toDouble();
        duration = routeData['duration'] as int;
        startLoc = routeData['startLocation'] as LatLng;
        endLoc = routeData['endLocation'] as LatLng;
      } else {
        // Fallback: generate simple route
        polyline = _mapsService.generateSimpleRoute(startLocation, endLocation);
        distance = _calculateDistance(polyline);
        duration = (distance / 1.4).round(); // Assume 1.4 m/s walking speed
        startLoc = startLocation;
        endLoc = endLocation;
      }

      // Get hotspots affecting route
      final hotspotsMap = SafetyScoreCalculator.getHotspotsAffectingRoute(
        route: polyline,
        allHotspots: _allHotspots,
      );

      final crimeHotspots = hotspotsMap['crime'] as List<Hotspot>;
      final lightingIssues = hotspotsMap['lighting'] as List<Hotspot>;

      // Calculate safety score
      final safetyScore = SafetyScoreCalculator.calculateSafetyScore(
        route: polyline,
        allHotspots: _allHotspots,
        isWomenSafeMode: _isWomenSafeMode,
        isNightTime: _isNightTime,
      );

      // Create RouteInfo
      _currentRoute = RouteInfo(
        polyline: polyline,
        safetyScore: safetyScore,
        distance: distance,
        duration: duration,
        crimeHotspots: crimeHotspots,
        lightingIssues: lightingIssues,
        totalHotspots: crimeHotspots.length + lightingIssues.length,
        startLocation: startLoc,
        endLocation: endLoc,
      );

      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Error finding route: $e';
      print(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Geocode address
  Future<LatLng?> _geocodeAddress(String address) async {
    final location = await _mapsService.geocodeAddress(address);
    return location ?? _mapsService.geocodeAddressFallback(address);
  }

  // Calculate approximate distance
  double _calculateDistance(List<LatLng> polyline) {
    double total = 0;
    for (int i = 0; i < polyline.length - 1; i++) {
      total += _distanceBetween(polyline[i], polyline[i + 1]);
    }
    return total;
  }

  double _distanceBetween(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    );
  }

  // Toggle Women Safe Mode
  void toggleWomenSafeMode() {
    _isWomenSafeMode = !_isWomenSafeMode;
    _recalculateRouteIfExists();
    notifyListeners();
  }

  // Update night time
  void updateNightTime(bool isNight) {
    _isNightTime = isNight;
    _recalculateRouteIfExists();
    notifyListeners();
  }

  // Update user location (for alerts)
  void updateUserLocation(LatLng location) {
    _currentUserLocation = location;
    _checkDangerZoneAlerts();
    notifyListeners();
  }

  // Recalculate route if exists
  void _recalculateRouteIfExists() {
    if (_currentRoute != null) {
      // Recalculate safety score
      final safetyScore = SafetyScoreCalculator.calculateSafetyScore(
        route: _currentRoute!.polyline,
        allHotspots: _allHotspots,
        isWomenSafeMode: _isWomenSafeMode,
        isNightTime: _isNightTime,
      );

      // Get updated hotspots
      final hotspotsMap = SafetyScoreCalculator.getHotspotsAffectingRoute(
        route: _currentRoute!.polyline,
        allHotspots: _allHotspots,
      );

      // Update route
      _currentRoute = RouteInfo(
        polyline: _currentRoute!.polyline,
        safetyScore: safetyScore,
        distance: _currentRoute!.distance,
        duration: _currentRoute!.duration,
        crimeHotspots: hotspotsMap['crime'] as List<Hotspot>,
        lightingIssues: hotspotsMap['lighting'] as List<Hotspot>,
        totalHotspots: (hotspotsMap['crime'] as List).length + (hotspotsMap['lighting'] as List).length,
        startLocation: _currentRoute!.startLocation,
        endLocation: _currentRoute!.endLocation,
      );

      notifyListeners();
    }
  }

  // Check for danger zone alerts
  void _checkDangerZoneAlerts() {
    if (_currentUserLocation == null || _currentRoute == null) return;

    for (var hotspot in _allHotspots) {
      if (hotspot.severity >= 4) {
        final distance = _distanceBetween(
          _currentUserLocation!,
          LatLng(hotspot.lat, hotspot.lng),
        );

        if (distance <= 50) {
          // Within 50 meters of high-severity hotspot
          // This will be handled by the UI layer
        }
      }
    }
  }

  // Clear route
  void clearRoute() {
    _currentRoute = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Report unsafe spot
  Future<void> reportUnsafeSpot({
    required double lat,
    required double lng,
    required String type,
    required int severity,
    String? description,
  }) async {
    try {
      await _firestoreService.reportUnsafeSpot(
        lat: lat,
        lng: lng,
        type: type,
        severity: severity,
        description: description,
      );
      // Hotspots will update automatically via Firestore stream
    } catch (e) {
      _errorMessage = 'Error reporting unsafe spot: $e';
      notifyListeners();
    }
  }
}

