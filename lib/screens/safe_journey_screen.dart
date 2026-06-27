import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';
import '../providers/route_provider.dart';
import '../widgets/location_input_field.dart';
import '../widgets/safety_score_card.dart';
import '../widgets/route_stats_card.dart';
import '../widgets/map_legend.dart';
import '../widgets/report_unsafe_spot_dialog.dart';
import 'dart:async';

class SafeJourneyScreen extends StatefulWidget {
  const SafeJourneyScreen({super.key});

  @override
  State<SafeJourneyScreen> createState() => _SafeJourneyScreenState();
}

class _SafeJourneyScreenState extends State<SafeJourneyScreen> {
  final _startController = TextEditingController(text: 'narayanaguda');
  final _destinationController = TextEditingController(text: 'secunderabad');
  GoogleMapController? _mapController;
  Timer? _locationTimer;
  bool _showDangerAlert = false;
  String? _dangerAlertMessage;

  @override
  void initState() {
    super.initState();
    _checkNightTime();
    _startLocationTracking();
  }

  void _checkNightTime() {
    final hour = DateTime.now().hour;
    final isNight = hour >= 19 || hour <= 6;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RouteProvider>().updateNightTime(isNight);
    });
  }

  void _startLocationTracking() {
    // Simulate user movement along route for demo
    _locationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final routeProvider = context.read<RouteProvider>();
      if (routeProvider.currentRoute != null && routeProvider.currentRoute!.polyline.isNotEmpty) {
        // Simulate moving along route
        final route = routeProvider.currentRoute!.polyline;
        if (route.length > 10) {
          final index = (DateTime.now().millisecondsSinceEpoch ~/ 3000) % (route.length - 10);
          routeProvider.updateUserLocation(route[index]);
          _checkDangerZoneAlerts(route[index], routeProvider);
        }
      }
    });
  }

  void _checkDangerZoneAlerts(LatLng userLocation, RouteProvider provider) {
    for (var hotspot in provider.allHotspots) {
      if (hotspot.severity >= 4) {
        final distance = _calculateDistance(
          userLocation,
          LatLng(hotspot.lat, hotspot.lng),
        );

        if (distance <= 50 && !_showDangerAlert) {
          setState(() {
            _showDangerAlert = true;
            _dangerAlertMessage = '⚠️ High-risk area nearby: ${hotspot.description ?? hotspot.type}';
          });

          // Auto-dismiss after 5 seconds
          Future.delayed(const Duration(seconds: 5), () {
            if (mounted) {
              setState(() {
                _showDangerAlert = false;
              });
            }
          });
        }
      }
    }
  }

  double _calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    );
  }

  Future<void> _findRoute() async {
    final routeProvider = context.read<RouteProvider>();
    await routeProvider.findSafeRoute(
      startAddress: _startController.text.trim(),
      destinationAddress: _destinationController.text.trim(),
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
  }

  void _showReportDialog() {
    showDialog(
      context: context,
      builder: (context) => ReportUnsafeSpotDialog(
        onReport: (lat, lng, type, severity, description) async {
          final provider = context.read<RouteProvider>();
          await provider.reportUnsafeSpot(
            lat: lat,
            lng: lng,
            type: type,
            severity: severity,
            description: description,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Unsafe spot reported! Route will update.')),
            );
          }
        },
      ),
    );
  }

  void _handleSOS() async {
    final provider = context.read<RouteProvider>();
    final location = provider.currentUserLocation ??
        (provider.currentRoute != null
            ? provider.currentRoute!.startLocation
            : const LatLng(17.3850, 78.4867));

    final message =
        '🚨 SOS: I am in danger. My current location is: ${location.latitude}, ${location.longitude}. '
        'Please help!';

    // Use share_plus to share SOS message
    try {
      await Share.share(
        message,
        subject: 'SOS Alert - SafeJourney',
      );
    } catch (e) {
      // Fallback: show dialog with message
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('🚨 SOS Alert'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Copy this message and share it:'),
                const SizedBox(height: 12),
                SelectableText(message),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: message));
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Message copied to clipboard')),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy'),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Share.share(message);
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _startController.dispose();
    _destinationController.dispose();
    _locationTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          Consumer<RouteProvider>(
            builder: (context, provider, _) {
              return GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(17.3850, 78.4867),
                  zoom: 12,
                ),
                onMapCreated: (controller) {
                  _mapController = controller;
                },
                myLocationButtonEnabled: true,
                myLocationEnabled: true,
                zoomControlsEnabled: true,
                polylines: _buildPolylines(provider),
                markers: _buildMarkers(provider),
              );
            },
          ),

          // Top input section
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: _buildInputSection(context),
          ),

          // Map legend
          Positioned(
            top: 200,
            right: 16,
            child: const MapLegend(),
          ),

          // Bottom safety info
          Consumer<RouteProvider>(
            builder: (context, provider, _) {
              if (provider.currentRoute == null) {
                return const SizedBox.shrink();
              }
              return Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildBottomSheet(provider),
              );
            },
          ),

          // Danger alert
          if (_showDangerAlert)
            Positioned(
              top: 100,
              left: 16,
              right: 16,
              child: _buildDangerAlert(),
            ),

          // FABs
          Positioned(
            bottom: 100,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton(
                  heroTag: 'sos',
                  onPressed: _handleSOS,
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.warning, color: Colors.white),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  heroTag: 'report',
                  onPressed: _showReportDialog,
                  backgroundColor: Colors.orange,
                  child: const Icon(Icons.report, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection(BuildContext context) {
    final provider = context.watch<RouteProvider>();
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'SafeJourney',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            LocationInputField(
              controller: _startController,
              label: 'Start Location',
              icon: Icons.location_on,
            ),
            const SizedBox(height: 12),
            LocationInputField(
              controller: _destinationController,
              label: 'Destination',
              icon: Icons.location_on,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: provider.isLoading ? null : _findRoute,
                    icon: provider.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search),
                    label: Text(provider.isLoading ? 'Finding...' : 'Find Safe Route'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF764ba2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: provider.isWomenSafeMode,
                  onChanged: (_) => provider.toggleWomenSafeMode(),
                ),
                const Text(
                  'Women\nSafe',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheet(RouteProvider provider) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.3,
      maxChildSize: 0.7,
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
              SafetyScoreCard(route: provider.currentRoute!),
              const SizedBox(height: 16),
              RouteStatsCard(route: provider.currentRoute!),
              const SizedBox(height: 16),
              Text(
                provider.currentRoute!.routeAnalysis,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDangerAlert() {
    return Card(
      color: Colors.red,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.warning, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _dangerAlertMessage ?? 'High-risk area nearby!',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                setState(() {
                  _showDangerAlert = false;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Set<Polyline> _buildPolylines(RouteProvider provider) {
    if (provider.currentRoute == null) return {};

    final route = provider.currentRoute!;
    return {
      Polyline(
        polylineId: const PolylineId('route'),
        points: route.polyline,
        color: Colors.blue,
        width: 5,
        patterns: [],
      ),
    };
  }

  Set<Marker> _buildMarkers(RouteProvider provider) {
    if (provider.currentRoute == null) return {};

    final route = provider.currentRoute!;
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
      final hotspot = route.lightingIssues[i];
      markers.add(Marker(
        markerId: MarkerId('lighting_$i'),
        position: LatLng(hotspot.lat, hotspot.lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
        infoWindow: InfoWindow(
          title: 'Poorly Lit Area',
          snippet: 'Severity: ${hotspot.severity}/5',
        ),
      ));
    }

    return markers;
  }
}

