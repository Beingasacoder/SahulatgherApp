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
    this.createdAt,
  });

  factory WorkerModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return WorkerModel(
      uid: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      profession: data['profession'] ?? '',
      skills: List<String>.from(data['skills'] ?? []),
      city: data['city'] ?? '',
      workArea: data['workArea'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalJobs: (data['totalJobs'] ?? 0) as int,
      bio: data['bio'] as String?,
      dailyRate: (data['dailyRate'] ?? 0).toDouble(),
      isAvailable: data['isAvailable'] ?? true,
      verificationStatus: data['verificationStatus'] ?? 'pending',
      cnic: data['cnic'] ?? '',
      experienceYears: (data['experienceYears'] ?? 0) as int,
      cnicUrl: data['cnicUrl'] as String?,
      certificateUrl: data['certificateUrl'] as String?,
      profilePicUrl: data['profilePicUrl'] as String?,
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
    'cnic': cnic,
    'experienceYears': experienceYears,
    if (cnicUrl != null) 'cnicUrl': cnicUrl,
    if (certificateUrl != null) 'certificateUrl': certificateUrl,
    if (profilePicUrl != null) 'profilePicUrl': profilePicUrl,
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
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
