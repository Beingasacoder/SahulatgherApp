import 'package:cloud_firestore/cloud_firestore.dart';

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
}
