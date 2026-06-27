import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/hotspot.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all crime hotspots
  Stream<List<Hotspot>> getCrimeHotspots() {
    return _firestore
        .collection('crime_hotspots')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Hotspot.fromFirestore(doc))
            .toList());
  }

  // Fetch all lighting issues
  Stream<List<Hotspot>> getLightingIssues() {
    return _firestore
        .collection('lighting_issues')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Hotspot.fromFirestore(doc))
            .toList());
  }

  // Fetch all hotspots (crime + lighting)
  Future<List<Hotspot>> getAllHotspots() async {
    try {
      final crimeSnapshot = await _firestore.collection('crime_hotspots').get();
      final lightingSnapshot = await _firestore.collection('lighting_issues').get();

      final hotspots = <Hotspot>[];
      hotspots.addAll(crimeSnapshot.docs.map((doc) => Hotspot.fromFirestore(doc)));
      hotspots.addAll(lightingSnapshot.docs.map((doc) => Hotspot.fromFirestore(doc)));

      return hotspots;
    } catch (e) {
      print('Error fetching hotspots: $e');
      return [];
    }
  }

  // Report unsafe spot
  Future<void> reportUnsafeSpot({
    required double lat,
    required double lng,
    required String type, // "crime" or "lighting"
    required int severity, // 1-5
    String? description,
  }) async {
    try {
      final collection = type == 'crime' ? 'crime_hotspots' : 'lighting_issues';
      
      await _firestore.collection(collection).add({
        'lat': lat,
        'lng': lng,
        'type': type,
        'severity': severity,
        'description': description ?? '',
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error reporting unsafe spot: $e');
      rethrow;
    }
  }

  // Initialize sample data for demo
  Future<void> initializeSampleData() async {
    try {
      // Check if data exists
      final crimeCheck = await _firestore.collection('crime_hotspots').limit(1).get();
      if (crimeCheck.docs.isNotEmpty) return;

      // Sample crime hotspots (Hyderabad area)
      final sampleCrime = [
        {'lat': 17.3850, 'lng': 78.4867, 'severity': 5, 'type': 'crime', 'description': 'Snatching reported'},
        {'lat': 17.4000, 'lng': 78.5000, 'severity': 4, 'type': 'crime', 'description': 'Theft incident'},
        {'lat': 17.4100, 'lng': 78.5100, 'severity': 5, 'type': 'crime', 'description': 'High crime area'},
        {'lat': 17.4200, 'lng': 78.5200, 'severity': 3, 'type': 'crime', 'description': 'Minor incidents'},
      ];

      for (var data in sampleCrime) {
        await _firestore.collection('crime_hotspots').add({
          ...data,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }

      // Sample lighting issues
      final sampleLighting = [
        {'lat': 17.3900, 'lng': 78.4900, 'severity': 4, 'type': 'lighting', 'description': 'No street lights'},
        {'lat': 17.4050, 'lng': 78.5050, 'severity': 3, 'type': 'lighting', 'description': 'Dim lighting'},
        {'lat': 17.4150, 'lng': 78.5150, 'severity': 5, 'type': 'lighting', 'description': 'Very dark area'},
        {'lat': 17.4250, 'lng': 78.5250, 'severity': 3, 'type': 'lighting', 'description': 'Poorly lit'},
      ];

      for (var data in sampleLighting) {
        await _firestore.collection('lighting_issues').add({
          ...data,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error initializing sample data: $e');
    }
  }
}

