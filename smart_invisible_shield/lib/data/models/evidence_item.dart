import 'package:cloud_firestore/cloud_firestore.dart';

class EvidenceItem {
  final String id;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final List<String> filePaths;
  final bool isUploaded;

  EvidenceItem({
    required this.id,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.filePaths,
    this.isUploaded = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': Timestamp.fromDate(timestamp),
      'latitude': latitude,
      'longitude': longitude,
      'filePaths': filePaths,
      'isUploaded': isUploaded,
    };
  }

  factory EvidenceItem.fromMap(Map<String, dynamic> map, String id) {
    return EvidenceItem(
      id: id,
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      filePaths: List<String>.from(map['filePaths'] ?? []),
      isUploaded: map['isUploaded'] ?? false,
    );
  }
}
