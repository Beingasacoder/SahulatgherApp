import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerModel {
  final String uid;
  final String name;
  final String phone;
  final String profession;
  final List<String> skills;
  final String city;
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
    final data = doc.data() as Map<String, dynamic>;
    return WorkerModel(
      uid: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      profession: data['profession'] ?? '',
      skills: List<String>.from(data['skills'] ?? []),
      city: data['city'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalJobs: (data['totalJobs'] ?? 0) as int,
      bio: data['bio'],
      dailyRate: (data['dailyRate'] ?? 0).toDouble(),
      isAvailable: data['isAvailable'] ?? true,
      verificationStatus: data['verificationStatus'] ?? 'pending',
      cnic: data['cnic'] ?? '',
      experienceYears: (data['experienceYears'] ?? 0) as int,
      cnicUrl: data['cnicUrl'],
      certificateUrl: data['certificateUrl'],
      profilePicUrl: data['profilePicUrl'],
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
    'rating': rating,
    'totalJobs': totalJobs,
    if (bio != null) 'bio': bio,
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
}
