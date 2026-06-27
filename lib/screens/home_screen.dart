import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/route_provider.dart';
import '../services/firestore_service.dart';
import '../widgets/safety_info_card.dart';
import '../widgets/route_input_card.dart';
import 'dart:math' as math;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  GoogleMapController? _mapController;
  bool _isNightMode = false;

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
    _checkNightMode();
    _setupRealTimeListeners();
  }

  void _initializeFirebase() async {
    try {
      await _firestoreService.initializeSampleData();
    } catch (e) {
      print('Firebase initialization error: $e');
    }
  }

  void _checkNightMode() {
    final hour = DateTime.now().hour;
    _isNightMode = hour >= 19 || hour <= 6;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RouteProvider>().updateNightTime(_isNightMode);
    });
  }

  void _setupRealTimeListeners() {
    // Real-time updates are handled by RouteProvider.initialize()
    // which listens to Firestore streams automatically
    // No need for manual subscriptions here
  }


  Future<void> _findRoute(String start, String end) async {
    final routeProvider = context.read<RouteProvider>();
    
    try {
      await routeProvider.findSafeRoute(
        startAddress: start,
        destinationAddress: end,
      );

      // Update map bounds
      if (_mapController != null && routeProvider.currentRoute != null) {
        final route = routeProvider.currentRoute!;
        final bounds = LatLngBounds(
          southwest: LatLng(
            route.startLocation.latitude < route.endLocation.latitude
                ? route.startLocation.latitude
                : route.endLocation.latitude,
            route.startLocation.longitude < route.endLocation.longitude
                ? route.startLocation.longitude
                : route.endLocation.longitude,
          ),
          northeast: LatLng(
            route.startLocation.latitude > route.endLocation.latitude
                ? route.startLocation.latitude
                : route.endLocation.latitude,
            route.startLocation.longitude > route.endLocation.longitude
                ? route.startLocation.longitude
                : route.endLocation.longitude,
          ),
        );
        _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error finding route: $e')),
        );
      }
    }
  }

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


  Set<Polyline> _buildRoutePolylines() {
    final routeProvider = context.watch<RouteProvider>();
    final route = routeProvider.currentRoute;
    
    if (route == null) return {};

    final polylines = <Polyline>{};
    
    // Create segments based on danger zones
    final segments = <List<LatLng>>[];
    var currentSegment = <LatLng>[];
    var currentColor = Colors.blue;

    for (var point in route.polyline) {
      final latLng = point;
      
      // Check if point is in danger zone (check crime hotspots)
      var pointColor = Colors.blue;
      for (var hotspot in route.crimeHotspots) {
        final dist = _calculateDistance(
          point.latitude,
          point.longitude,
          hotspot.lat,
          hotspot.lng,
        );
        if (dist < 0.005) {
          pointColor = hotspot.severity >= 4 ? Colors.red : Colors.orange;
          break;
        }
      }

      // Check if point is poorly lit
      if (pointColor == Colors.blue) {
        for (var issue in route.lightingIssues) {
          final dist = _calculateDistance(
            point.latitude,
            point.longitude,
            issue.lat,
            issue.lng,
          );
          if (dist < 0.005) {
            pointColor = Colors.yellow;
            break;
          }
        }
      }

      if (pointColor != currentColor && currentSegment.isNotEmpty) {
        segments.add([...currentSegment]);
        polylines.add(Polyline(
          polylineId: PolylineId('segment_${polylines.length}'),
          points: currentSegment,
          color: currentColor,
          width: 6,
        ));
        currentSegment = [latLng];
        currentColor = pointColor;
      } else {
        currentSegment.add(latLng);
        currentColor = pointColor;
      }
    }

    if (currentSegment.isNotEmpty) {
      polylines.add(Polyline(
        polylineId: PolylineId('segment_${polylines.length}'),
        points: currentSegment,
        color: currentColor,
        width: 6,
      ));
    }

    return polylines;
  }

  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double R = 6371;
    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLng = (lng2 - lng1) * math.pi / 180;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.sin(dLng / 2) * math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return R * c;
  }

  Set<Marker> _buildMarkers() {
    final routeProvider = context.watch<RouteProvider>();
    final route = routeProvider.currentRoute;
    
    if (route == null) return {};

    final markers = <Marker>{};

    // Start marker
    markers.add(Marker(
      markerId: const MarkerId('start'),
      position: route.startLocation,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: const InfoWindow(title: 'Start'),
    ));

    // End marker
    markers.add(Marker(
      markerId: const MarkerId('end'),
      position: route.endLocation,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      infoWindow: const InfoWindow(title: 'Destination'),
    ));

    // Crime hotspots
    for (int i = 0; i < route.crimeHotspots.length; i++) {
      final hotspot = route.crimeHotspots[i];
      markers.add(Marker(
        markerId: MarkerId('crime_$i'),
        position: LatLng(hotspot.lat, hotspot.lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: 'Crime Hotspot',
          snippet: 'Severity: ${hotspot.severity}/5',
        ),
      ));
    }

    // Lighting issues
    for (int i = 0; i < route.lightingIssues.length; i++) {
      final issue = route.lightingIssues[i];
      markers.add(Marker(
        markerId: MarkerId('lighting_$i'),
        position: LatLng(issue.lat, issue.lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
        infoWindow: InfoWindow(
          title: 'Poorly Lit Area',
          snippet: 'Severity: ${issue.severity}/5',
        ),
      ));
    }

    // Danger zones are already covered by crime hotspots and lighting issues

    return markers;
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routeProvider = context.watch<RouteProvider>();
    final route = routeProvider.currentRoute;

    return Scaffold(
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(17.3850, 78.4867),
              zoom: 12,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            polylines: _buildRoutePolylines(),
            markers: _buildMarkers(),
            mapType: MapType.normal,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
          ),

          // Top input card
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: RouteInputCard(
              onFindRoute: _findRoute,
              isLoading: routeProvider.isLoading,
            ),
          ),

          // Bottom safety info card
          if (route != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafetyInfoCard(
                route: route,
                safetyColor: _getSafetyColor(route.safetyScore),
                safetyMessage: _getSafetyMessage(route.safetyScore),
                onReportDanger: () async {
                  if (route.polyline.isNotEmpty) {
                    final randomPoint = route.polyline[
                        (route.polyline.length * 0.5).round()];
                    try {
                      await _firestoreService.reportUnsafeSpot(
                        lat: randomPoint.latitude,
                        lng: randomPoint.longitude,
                        type: 'crime',
                        severity: 3,
                        description: 'User reported unsafe area',
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Danger zone reported! Route updating...'),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error reporting: $e')),
                        );
                      }
                    }
                  }
                },
                onToggleNightMode: (value) {
                  setState(() {
                    _isNightMode = value;
                  });
                  routeProvider.updateNightTime(value);
                },
                isNightMode: _isNightMode,
              ),
            ),
        ],
      ),
    );
  }
}

