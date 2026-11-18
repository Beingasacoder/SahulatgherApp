import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String phone;
  final String? role; // 'client', 'worker', 'business'
  final String? name;
  final String? profilePicUrl;
  final String? city;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const UserModel({
    required this.uid,
    required this.phone,
    this.role,
    this.name,
    this.profilePicUrl,
    this.city,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: data['uid'] ?? doc.id,
      phone: data['phone'] ?? '',
      role: data['role'],
      name: data['name'],
      profilePicUrl: data['profilePicUrl'],
      city: data['city'],
      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'uid': uid,
    'phone': phone,
    if (role != null) 'role': role,
    if (name != null) 'name': name,
    if (profilePicUrl != null) 'profilePicUrl': profilePicUrl,
    if (city != null) 'city': city,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  UserModel copyWith({String? name, String? role, String? profilePicUrl, String? city}) {
    return UserModel(
      uid: uid,
      phone: phone,
      role: role ?? this.role,
      name: name ?? this.name,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      city: city ?? this.city,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
