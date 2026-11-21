import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerModel {
  final String uid;
  final String name;
  final String phone;
  final String profession;
  final List<String> skills;
  final String city;
  final String workArea;
  final double rating;
  final int totalJobs;
  final String? bio;
  final double dailyRate;
  final bool isAvailable;
  final String verificationStatus; // 'pending', 'verified', 'rejected'
  final String cnic;
  final int experienceYears;
  final String? cnicUrl;
  final String? certificateUrl;
  final String? profilePicUrl;
  final Map<String, dynamic>? verificationDocuments;
  final Map<String, dynamic>? availability;
  final Map<String, dynamic>? verification;
  final Map<String, dynamic>? badges;
  final bool isVerified;
  final double? lat;
  final double? lng;
  final String? geohash;
  final Map<String, dynamic>? location;
  final Timestamp? createdAt;

  const WorkerModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.profession,
    this.skills = const [],
    this.city = '',
    this.workArea = '',
    this.rating = 0.0,
    this.totalJobs = 0,
    this.bio,
    this.dailyRate = 0,
    this.isAvailable = true,
    this.verificationStatus = 'pending',
    this.cnic = '',
    this.experienceYears = 0,
    this.cnicUrl,
    this.certificateUrl,
    this.profilePicUrl,
    this.verificationDocuments,
    this.availability,
    this.verification,
    this.badges,
    this.isVerified = false,
    this.lat,
    this.lng,
    this.geohash,
    this.location,
    this.createdAt,
  });

  factory WorkerModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final rawLoc = data['location'] as Map<String, dynamic>?;
    final parsedLat = (data['lat'] as num?)?.toDouble() ??
        (rawLoc != null ? (rawLoc['lat'] as num?)?.toDouble() : null);
    final parsedLng = (data['lng'] as num?)?.toDouble() ??
        (rawLoc != null ? (rawLoc['lng'] as num?)?.toDouble() : null);
    final parsedGeohash = (data['geohash'] as String?) ??
        (rawLoc != null ? rawLoc['geohash'] as String? : null);

    final rawVerif = data['verification'] as Map<String, dynamic>?;
    final verifStatus = (rawVerif?['status'] as String?) ??
        (data['verificationStatus'] as String?) ??
        'draft';
    final isVerif = data['isVerified'] == true || verifStatus == 'approved';

    return WorkerModel(
      uid: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      profession: data['profession'] ?? '',
      skills: List<String>.from(data['skills'] ?? []),
      city: data['city'] ?? '',
      workArea: data['workArea'] ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      totalJobs: (data['totalJobs'] as num?)?.toInt() ?? 0,
      bio: data['bio'] as String?,
      dailyRate: (data['dailyRate'] as num?)?.toDouble() ?? 0.0,
      isAvailable: data['isAvailable'] ?? true,
      verificationStatus: verifStatus,
      cnic: data['cnic'] ?? '',
      experienceYears: (data['experienceYears'] as num?)?.toInt() ?? 0,
      cnicUrl: data['cnicUrl'] as String?,
      certificateUrl: data['certificateUrl'] as String?,
      profilePicUrl: data['profilePicUrl'] as String?,
      verificationDocuments:
          data['verificationDocuments'] as Map<String, dynamic>?,
      availability: data['availability'] as Map<String, dynamic>?,
      verification: rawVerif,
      badges: data['badges'] as Map<String, dynamic>?,
      isVerified: isVerif,
      lat: parsedLat,
      lng: parsedLng,
      geohash: parsedGeohash,
      location: rawLoc ??
          (parsedLat != null && parsedLng != null
              ? {
                  'lat': parsedLat,
                  'lng': parsedLng,
                  if (parsedGeohash != null) 'geohash': parsedGeohash,
                }
              : null),
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'uid': uid,
    'name': name,
    'phone': phone,
    'profession': profession,
    'skills': skills,
    'city': city,
    'workArea': workArea,
    'rating': rating,
    'totalJobs': totalJobs,
    'bio': bio ?? '',
    'dailyRate': dailyRate,
    'isAvailable': isAvailable,
    'verificationStatus': verificationStatus,
    'experienceYears': experienceYears,
    'isVerified': isVerified,
    if (verification != null) 'verification': verification,
    if (badges != null) 'badges': badges,
    if (certificateUrl != null) 'certificateUrl': certificateUrl,
    if (profilePicUrl != null) 'profilePicUrl': profilePicUrl,
    if (verificationDocuments != null)
      'verificationDocuments': verificationDocuments,
    if (availability != null) 'availability': availability,
    if (lat != null) 'lat': lat,
    if (lng != null) 'lng': lng,
    if (geohash != null) 'geohash': geohash,
    if (location != null) 'location': location,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  WorkerModel copyWith({
    String? uid,
    String? name,
    String? phone,
    String? profession,
    List<String>? skills,
    String? city,
    String? workArea,
    double? rating,
    int? totalJobs,
    String? bio,
    double? dailyRate,
    bool? isAvailable,
    String? verificationStatus,
    String? cnic,
    int? experienceYears,
    String? cnicUrl,
    String? certificateUrl,
    String? profilePicUrl,
    Map<String, dynamic>? verificationDocuments,
    Map<String, dynamic>? availability,
    Map<String, dynamic>? verification,
    Map<String, dynamic>? badges,
    bool? isVerified,
    double? lat,
    double? lng,
    String? geohash,
    Map<String, dynamic>? location,
    Timestamp? createdAt,
  }) {
    return WorkerModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      profession: profession ?? this.profession,
      skills: skills ?? this.skills,
      city: city ?? this.city,
      workArea: workArea ?? this.workArea,
      rating: rating ?? this.rating,
      totalJobs: totalJobs ?? this.totalJobs,
      bio: bio ?? this.bio,
      dailyRate: dailyRate ?? this.dailyRate,
      isAvailable: isAvailable ?? this.isAvailable,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      cnic: cnic ?? this.cnic,
      experienceYears: experienceYears ?? this.experienceYears,
      cnicUrl: cnicUrl ?? this.cnicUrl,
      certificateUrl: certificateUrl ?? this.certificateUrl,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      verificationDocuments:
          verificationDocuments ?? this.verificationDocuments,
      availability: availability ?? this.availability,
      verification: verification ?? this.verification,
      badges: badges ?? this.badges,
      isVerified: isVerified ?? this.isVerified,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      geohash: geohash ?? this.geohash,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
