import 'package:cloud_firestore/cloud_firestore.dart';

class AddressModel {
  final String id;
  final String type; // home | office | other
  final String label;
  final String line;
  final String area;
  final String city;
  final double lat;
  final double lng;
  final String geohash;
  final bool isDefault;
  final Timestamp? createdAt;

  const AddressModel({
    required this.id,
    required this.type,
    required this.label,
    required this.line,
    required this.area,
    required this.city,
    required this.lat,
    required this.lng,
    required this.geohash,
    this.isDefault = false,
    this.createdAt,
  });

  String get fullAddress =>
      [line, area, city].where((p) => p.trim().isNotEmpty).join(', ');

  factory AddressModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return AddressModel(
      id: doc.id,
      type: (data['type'] as String?) ?? 'home',
      label: (data['label'] as String?) ?? 'Home',
      line: (data['line'] as String?) ?? '',
      area: (data['area'] as String?) ?? '',
      city: (data['city'] as String?) ?? '',
      lat: (data['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (data['lng'] as num?)?.toDouble() ?? 0.0,
      geohash: (data['geohash'] as String?) ?? '',
      isDefault: data['isDefault'] == true,
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'type': type,
        'label': label,
        'line': line,
        'area': area,
        'city': city,
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
        'isDefault': isDefault,
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      };
}
