import 'package:cloud_firestore/cloud_firestore.dart';

/// Representation of a User document in the Firestore `users` collection.
/// Supported roles: 'client' | 'worker' | 'business' | 'admin'
/// Supported status: 'active' | 'blocked'
/// Supported language: 'ur' | 'en'
class UserModel {
  final String uid;
  final String phone;
  final String? role; // 'client' | 'worker' | 'business' | 'admin'
  final String? name;
  final String? photoUrl;
  final String? city;
  final String? bio;
  final String language; // 'ur' | 'en'
  final List<String> fcmTokens;
  final String status; // 'active' | 'blocked'
  final Timestamp? lastSeenAt;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  /// Backwards-compatibility getter for legacy views expecting `profilePicUrl`.
  String? get profilePicUrl => photoUrl;

  const UserModel({
    required this.uid,
    required this.phone,
    this.role = 'client',
    this.name,
    this.photoUrl,
    this.city,
    this.bio,
    this.language = 'en',
    this.fcmTokens = const [],
    this.status = 'active',
    this.lastSeenAt,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};

    // Safely parse fcmTokens list
    final rawTokens = data['fcmTokens'];
    List<String> parsedTokens = [];
    if (rawTokens is List) {
      parsedTokens = rawTokens.map((e) => e.toString()).toList();
    }

    return UserModel(
      uid: data['uid'] ?? doc.id,
      phone: data['phone'] ?? '',
      role: data['role'] as String? ?? 'client',
      name: data['name'] as String?,
      photoUrl: (data['photoUrl'] ?? data['profilePicUrl']) as String?,
      city: data['city'] as String?,
      bio: data['bio'] as String?,
      language: data['language'] as String? ?? 'en',
      fcmTokens: parsedTokens,
      status: data['status'] as String? ?? 'active',
      lastSeenAt: data['lastSeenAt'] as Timestamp?,
      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'uid': uid,
    'phone': phone,
    'role': role ?? 'client',
    'name': name ?? '',
    'photoUrl': photoUrl,
    'profilePicUrl': photoUrl, // backwards compatibility
    'city': city ?? '',
    if (bio != null) 'bio': bio,
    'language': language,
    'fcmTokens': fcmTokens,
    'status': status,
    if (lastSeenAt != null) 'lastSeenAt': lastSeenAt,
    if (createdAt != null) 'createdAt': createdAt,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  UserModel copyWith({
    String? uid,
    String? phone,
    String? role,
    String? name,
    String? photoUrl,
    String? profilePicUrl,
    String? city,
    String? bio,
    String? language,
    List<String>? fcmTokens,
    String? status,
    Timestamp? lastSeenAt,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      name: name ?? this.name,
      photoUrl: photoUrl ?? profilePicUrl ?? this.photoUrl,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      language: language ?? this.language,
      fcmTokens: fcmTokens ?? this.fcmTokens,
      status: status ?? this.status,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
