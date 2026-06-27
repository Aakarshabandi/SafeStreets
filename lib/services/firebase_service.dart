import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream for real-time crime data updates
  Stream<List<Map<String, dynamic>>> getCrimeDataStream() {
    try {
      return _firestore
          .collection('crime_data')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Stream for real-time user reports
  Stream<List<Map<String, dynamic>>> getUserReportsStream() {
    try {
      return _firestore
          .collection('user_reports')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Stream for poorly lit areas
  Stream<List<Map<String, dynamic>>> getPoorlyLitAreasStream() {
    try {
      return _firestore
          .collection('poorly_lit_areas')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Stream for accident zones
  Stream<List<Map<String, dynamic>>> getAccidentZonesStream() {
    try {
      return _firestore
          .collection('accident_zones')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Add user report
  Future<void> reportUnsafeArea({
    required double lat,
    required double lng,
    String type = 'unsafe',
    String description = '',
  }) async {
    try {
      await _firestore.collection('user_reports').add({
        'lat': lat,
        'lng': lng,
        'type': type,
        'description': description,
        'timestamp': FieldValue.serverTimestamp(),
        'verified': false,
      });

      // Update crime data if report is near existing crime location
      final nearbyCrime = await _firestore
          .collection('crime_data')
          .where('lat', isGreaterThan: lat - 0.01)
          .where('lat', isLessThan: lat + 0.01)
          .where('lng', isGreaterThan: lng - 0.01)
          .where('lng', isLessThan: lng + 0.01)
          .limit(1)
          .get();

      if (nearbyCrime.docs.isNotEmpty) {
        final doc = nearbyCrime.docs.first;
        await doc.reference.update({
          'crimeCount': FieldValue.increment(1),
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      } else {
        // Create new crime data entry
        await _firestore.collection('crime_data').add({
          'lat': lat,
          'lng': lng,
          'crimeCount': 1,
          'riskLevel': 'medium',
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error reporting unsafe area: $e');
      rethrow;
    }
  }

  // Initialize with sample data (for hackathon demo)
  Future<void> initializeSampleData() async {
    try {
      // Check if data already exists
      final crimeData = await _firestore.collection('crime_data').limit(1).get();
      if (crimeData.docs.isNotEmpty) return;
    } catch (e) {
      print('Firestore not available, using local data: $e');
      return; // Will use local/mock data
    }
    
    try {

      // Sample crime data (Hyderabad area)
      final sampleCrimeData = [
        {'lat': 17.3850, 'lng': 78.4867, 'crimeCount': 15, 'riskLevel': 'high'},
        {'lat': 17.4000, 'lng': 78.5000, 'crimeCount': 8, 'riskLevel': 'medium'},
        {'lat': 17.4100, 'lng': 78.5100, 'crimeCount': 12, 'riskLevel': 'high'},
        {'lat': 17.4200, 'lng': 78.5200, 'crimeCount': 5, 'riskLevel': 'medium'},
      ];

      for (var data in sampleCrimeData) {
        await _firestore.collection('crime_data').add({
          ...data,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }

      // Sample poorly lit areas
      final samplePoorlyLit = [
        {'lat': 17.3900, 'lng': 78.4900, 'severity': 'high'},
        {'lat': 17.4050, 'lng': 78.5050, 'severity': 'medium'},
        {'lat': 17.4150, 'lng': 78.5150, 'severity': 'high'},
        {'lat': 17.4250, 'lng': 78.5250, 'severity': 'medium'},
      ];

      for (var area in samplePoorlyLit) {
        await _firestore.collection('poorly_lit_areas').add(area);
      }

      // Sample accident zones
      final sampleAccidents = [
        {'lat': 17.3950, 'lng': 78.4950, 'accidents': 5},
        {'lat': 17.4100, 'lng': 78.5100, 'accidents': 3},
      ];

      for (var zone in sampleAccidents) {
        await _firestore.collection('accident_zones').add(zone);
      }
    } catch (e) {
      print('Error initializing sample data: $e');
    }
  }
}
