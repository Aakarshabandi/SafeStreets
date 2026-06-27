import 'package:cloud_firestore/cloud_firestore.dart';

class Hotspot {
  final String? id;
  final double lat;
  final double lng;
  final int severity; // 1-5
  final String type; // "crime" or "lighting"
  final String? description;
  final DateTime? timestamp;

  Hotspot({
    this.id,
    required this.lat,
    required this.lng,
    required this.severity,
    required this.type,
    this.description,
    this.timestamp,
  });

  // Create from Firestore document
  factory Hotspot.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Hotspot(
      id: doc.id,
      lat: (data['lat'] as num).toDouble(),
      lng: (data['lng'] as num).toDouble(),
      severity: data['severity'] as int? ?? 3,
      type: data['type'] as String? ?? 'crime',
      description: data['description'] as String?,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'lat': lat,
      'lng': lng,
      'severity': severity,
      'type': type,
      'description': description,
      'timestamp': timestamp != null ? Timestamp.fromDate(timestamp!) : FieldValue.serverTimestamp(),
    };
  }

  // Create from map
  factory Hotspot.fromMap(Map<String, dynamic> map) {
    return Hotspot(
      id: map['id'] as String?,
      lat: (map['lat'] as num).toDouble(),
      lng: (map['lng'] as num).toDouble(),
      severity: map['severity'] as int? ?? 3,
      type: map['type'] as String? ?? 'crime',
      description: map['description'] as String?,
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] is Timestamp
              ? (map['timestamp'] as Timestamp).toDate()
              : DateTime.parse(map['timestamp'].toString()))
          : null,
    );
  }
}

