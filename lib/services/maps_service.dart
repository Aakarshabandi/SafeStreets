import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_polyline_algorithm/google_polyline_algorithm.dart';

class MapsService {
  // Replace with your Google Maps API key
  static const String _apiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  static const String _directionsUrl = 'https://maps.googleapis.com/maps/api/directions/json';

  // Get route between two locations using Google Directions API
  Future<Map<String, dynamic>?> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final url = Uri.parse(
        '$_directionsUrl?origin=${origin.latitude},${origin.longitude}'
        '&destination=${destination.latitude},${destination.longitude}'
        '&key=$_apiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final leg = route['legs'][0];
          
          // Decode polyline
          final encodedPolyline = route['overview_polyline']['points'];
          final decodedPoints = decodePolyline(encodedPolyline);
          // decodePolyline returns List<List<num>> where each inner list is [lat, lng]
          final polyline = decodedPoints
              .map<LatLng>((point) => LatLng(
                    point[0].toDouble(),
                    point[1].toDouble(),
                  ))
              .toList();

          return {
            'polyline': polyline,
            'encodedPolyline': encodedPolyline,
            'distance': leg['distance']['value'], // in meters
            'duration': leg['duration']['value'], // in seconds
            'startLocation': LatLng(
              leg['start_location']['lat'],
              leg['start_location']['lng'],
            ),
            'endLocation': LatLng(
              leg['end_location']['lat'],
              leg['end_location']['lng'],
            ),
          };
        }
      }
      
      return null;
    } catch (e) {
      print('Error fetching route: $e');
      return null;
    }
  }

  // Fallback: Generate simple route if API fails
  List<LatLng> generateSimpleRoute(LatLng start, LatLng end) {
    final route = <LatLng>[];
    const steps = 40;
    
    // Create curved route using Bezier curve
    final midLat = (start.latitude + end.latitude) / 2;
    final midLng = (start.longitude + end.longitude) / 2;
    
    final dx = end.longitude - start.longitude;
    final dy = end.latitude - start.latitude;
    final perpX = -dy * 0.3;
    final perpY = dx * 0.3;
    
    final controlLat = midLat + perpY;
    final controlLng = midLng + perpX;
    
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final lat = (1 - t) * (1 - t) * start.latitude +
          2 * (1 - t) * t * controlLat +
          t * t * end.latitude;
      final lng = (1 - t) * (1 - t) * start.longitude +
          2 * (1 - t) * t * controlLng +
          t * t * end.longitude;
      
      route.add(LatLng(lat, lng));
    }
    
    return route;
  }

  // Geocode address to coordinates
  Future<LatLng?> geocodeAddress(String address) async {
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json'
        '?address=${Uri.encodeComponent(address)}'
        '&key=$_apiKey',
      );

      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final location = data['results'][0]['geometry']['location'];
          return LatLng(location['lat'], location['lng']);
        }
      }
      
      return null;
    } catch (e) {
      print('Error geocoding: $e');
      return null;
    }
  }

  // Fallback geocoding for demo locations
  LatLng? geocodeAddressFallback(String address) {
    final locations = {
      'narayanaguda': LatLng(17.3850, 78.4867),
      'secunderabad': LatLng(17.4399, 78.4983),
      'hyderabad': LatLng(17.3850, 78.4867),
      'begumpet': LatLng(17.4333, 78.4667),
    };
    
    return locations[address.toLowerCase()];
  }
}
