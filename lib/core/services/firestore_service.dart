import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Save or update a user document in the 'users' collection with full schema support:
  /// - role: 'client' | 'worker' | 'business' | 'admin'
  /// - name: String
  /// - phone: String
  /// - photoUrl: String? (also writes profilePicUrl for backwards compatibility)
  /// - city: String
  /// - language: 'ur' | 'en' (default 'en')
  /// - fcmTokens: `List<String>` (default [])
  /// - status: 'active' | 'blocked' (default 'active')
  /// - createdAt: Server Timestamp
  Future<void> saveUser({
    required String uid,
    required String phone,
    String? role, // 'client', 'worker', 'business', 'admin'
    String? name,
    String? photoUrl,
    String? city,
    String? language,
    List<String>? fcmTokens,
    String? status,
  }) async {
    final docRef = _db.collection('users').doc(uid);
    final docSnapshot = await docRef.get();

    final now = FieldValue.serverTimestamp();
    final effectivePhotoUrl = photoUrl;

    if (!docSnapshot.exists) {
      // New user registration: enforce complete default schema
      final Map<String, dynamic> initialData = {
        'uid': uid,
        'phone': phone,
        'role': role ?? 'client',
        'name': name ?? '',
        'nameLower': (name ?? '').trim().toLowerCase(),
        'photoUrl': effectivePhotoUrl,
        'profilePicUrl': effectivePhotoUrl,
        'city': city ?? '',
        'language': language ?? 'en',
        'fcmTokens': fcmTokens ?? <String>[],
        'status': status ?? 'active',
        'dueAmount': 0,
        'createdAt': now,
        'updatedAt': now,
      };
      await docRef.set(initialData);
    } else {
      // Existing user update: merge updates and populate any missing default fields
      final existingData = docSnapshot.data() ?? {};
      final Map<String, dynamic> updateData = {
        'uid': uid,
        'phone': phone,
        'updatedAt': now,
      };

      if (role != null) updateData['role'] = role;
      if (name != null) {
        updateData['name'] = name;
        updateData['nameLower'] = name.trim().toLowerCase();
      }
      if (effectivePhotoUrl != null) {
        updateData['photoUrl'] = effectivePhotoUrl;
        updateData['profilePicUrl'] = effectivePhotoUrl;
      }
      if (city != null) updateData['city'] = city;
      if (language != null) updateData['language'] = language;
      if (fcmTokens != null) updateData['fcmTokens'] = fcmTokens;
      if (status != null) updateData['status'] = status;

      // Ensure legacy documents obtain missing schema fields
      if (!existingData.containsKey('createdAt')) updateData['createdAt'] = now;
      if (!existingData.containsKey('language') && language == null) updateData['language'] = 'en';
      if (!existingData.containsKey('status') && status == null) updateData['status'] = 'active';
      if (!existingData.containsKey('fcmTokens') && fcmTokens == null) updateData['fcmTokens'] = <String>[];

      await docRef.set(updateData, SetOptions(merge: true));
    }
  }

  /// Retrieve the role string for the given [uid], or null if not found.
  Future<String?> getUserRole(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return doc.data()?['role'] as String?;
    }
    return null;
  }

  /// Update user profile details (name, email, phone, city, photoUrl, language, status, fcmTokens).
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    String? email,
    required String phone,
    required String city,
    String? photoUrl,
    String? profilePicUrl,
    String? language,
    String? status,
    List<String>? fcmTokens,
    String? bio,
  }) async {
    final finalPhotoUrl = photoUrl ?? profilePicUrl;
    final Map<String, dynamic> updateData = {
      'uid': uid,
      'name': name,
      'nameLower': name.trim().toLowerCase(),
      if (email != null && email.isNotEmpty) 'email': email,
      'phone': phone,
      'city': city,
      if (bio != null) 'bio': bio,
      if (finalPhotoUrl != null) ...{
        'photoUrl': finalPhotoUrl,
        'profilePicUrl': finalPhotoUrl,
      },
      if (language != null) 'language': language,
      if (status != null) 'status': status,
      if (fcmTokens != null) 'fcmTokens': fcmTokens,
      'lastSeenAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _db.collection('users').doc(uid).set(
      updateData,
      SetOptions(merge: true),
    );
  }

  /// Register or add an FCM token to a user's `fcmTokens` array.
  Future<void> addFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).set(
      {
        'fcmTokens': FieldValue.arrayUnion([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Remove an FCM token from a user's `fcmTokens` array.
  Future<void> removeFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).set(
      {
        'fcmTokens': FieldValue.arrayRemove([token]),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Update preferred language ('ur' or 'en').
  Future<void> updateLanguage(String uid, String language) async {
    await _db.collection('users').doc(uid).set(
      {
        'language': language,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Update user status ('active' or 'blocked').
  Future<void> updateStatus(String uid, String status) async {
    await _db.collection('users').doc(uid).set(
      {
        'status': status,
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

  /// Live Stream of a user's profile document from Firestore.
  Stream<UserModel?> userStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  DateTime? _lastSeenWrittenAt;

  /// Updates arbitrary fields on users/{uid} with updatedAt serverTimestamp.
  Future<void> updateUserFields(String uid, Map<String, dynamic> fields) async {
    await _db.collection('users').doc(uid).set(
      {
        ...fields,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Updates users/{uid}.lastSeenAt at most once every 5 minutes.
  Future<void> updateLastSeenIfNeeded(String uid) async {
    final now = DateTime.now();
    if (_lastSeenWrittenAt != null &&
        now.difference(_lastSeenWrittenAt!) < const Duration(minutes: 5)) {
      return;
    }
    _lastSeenWrittenAt = now;
    try {
      await _db.collection('users').doc(uid).update({
        'lastSeenAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }
}
