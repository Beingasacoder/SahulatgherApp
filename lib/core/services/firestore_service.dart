import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Save or update a user document in the 'users' collection.
  Future<void> saveUser({
    required String uid,
    required String phone,
    String? role, // 'client', 'worker', or 'business'
  }) async {
    await _db.collection('users').doc(uid).set(
      {
        'uid': uid,
        'phone': phone,
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Retrieve the role string for the given [uid], or null if not found.
  Future<String?> getUserRole(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return doc.data()?['role'] as String?;
    }
    return null;
  }

  /// Update full user profile details (name, email, phone, city, profilePicUrl).
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    String? email,
    required String phone,
    required String city,
    String? profilePicUrl,
  }) async {
    await _db.collection('users').doc(uid).set(
      {
        'uid': uid,
        'name': name,
        if (email != null && email.isNotEmpty) 'email': email,
        'phone': phone,
        'city': city,
        if (profilePicUrl != null) 'profilePicUrl': profilePicUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Retrieve the full user document map, or null if not found.
  Future<Map<String, dynamic>?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  /// Live Stream of a user's profile document from Firestore
  Stream<UserModel?> userStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }
}
