import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dart_geohash/dart_geohash.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final workerServiceProvider = Provider<WorkerService>((ref) => WorkerService());

final currentWorkerProfileProvider = StreamProvider<WorkerModel?>((ref) {
  final user = ref.watch(firebaseUserProvider).value ??
      ref.watch(authServiceProvider).currentUser;
  if (user == null) return Stream.value(null);
  return ref.watch(workerServiceProvider).workerStream(user.uid);
});

class WorkerService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('workers');

  Stream<WorkerModel?> workerStream(String uid) {
    return _col.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return WorkerModel.fromFirestore(doc);
    });
  }

  Future<void> saveWorkerProfile(WorkerModel worker) async {
    await _col.doc(worker.uid).set({
      ...worker.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> submitVerificationDocuments({
    required String uid,
    required Map<String, String> documents,
  }) async {
    final updateData = <String, dynamic>{
      'verificationStatus': 'submitted',
      'verification.status': 'submitted',
      'verification.submittedAt': FieldValue.serverTimestamp(),
      'isVerified': false,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _col.doc(uid).set(updateData, SetOptions(merge: true));
    await _db.collection('users').doc(uid).set({
      'verificationStatus': 'submitted',
      'isVerified': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveAvailabilitySchedule({
    required String uid,
    required bool isOnline,
    required List<String> days,
    required String startTime,
    required String endTime,
    required double serviceRadiusKm,
    required bool emergencyJobs,
  }) async {
    final availability = {
      'online': isOnline,
      'isOnline': isOnline,
      'days': days,
      'startTime': startTime,
      'endTime': endTime,
      'radiusKm': serviceRadiusKm,
      'serviceRadiusKm': serviceRadiusKm,
      'emergency': emergencyJobs,
      'emergencyJobs': emergencyJobs,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _col.doc(uid).set({
      'isAvailable': isOnline,
      'availability': availability,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> toggleOnlineStatus(String uid, bool isOnline) async {
    await _col.doc(uid).set({
      'isAvailable': isOnline,
      'availability': {
        'online': isOnline,
        'isOnline': isOnline,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateWorkerLocation({
    required String uid,
    required double lat,
    required double lng,
    String? workArea,
    String? city,
  }) async {
    final hasher = GeoHasher();
    final geohash = hasher.encode(lat, lng, precision: 9);

    final data = <String, dynamic>{
      'lat': lat,
      'lng': lng,
      'geohash': geohash,
      'location': {
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
      },
      if (workArea != null && workArea.isNotEmpty) 'workArea': workArea,
      if (city != null && city.isNotEmpty) 'city': city,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _col.doc(uid).set(data, SetOptions(merge: true));
  }

  Stream<List<WorkerModel>> workersByCategory(String profession) {
    return _col
        .where('profession', isEqualTo: profession)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(WorkerModel.fromFirestore).toList();
          list.sort((a, b) => b.rating.compareTo(a.rating));
          return list;
        });
  }

  Stream<List<WorkerModel>> allAvailableWorkers() {
    return _col
        .where('isAvailable', isEqualTo: true)
        .orderBy('rating', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(WorkerModel.fromFirestore).toList());
  }

  Future<WorkerModel?> getWorker(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    return WorkerModel.fromFirestore(doc);
  }

  /// Paginated one-time query of approved workers for Browse Workers (Spark budget: no listener).
  Future<({List<WorkerModel> workers, DocumentSnapshot? lastDoc})>
      queryApprovedWorkers({
    required String categoryId,
    String? city,
    bool onlineOnly = false,
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    Query q = _col
        .where('verification.status', isEqualTo: 'approved')
        .where('categoryIds', arrayContains: categoryId);
    if (city != null && city.trim().isNotEmpty) {
      q = q.where('city', isEqualTo: city.trim());
    }
    if (onlineOnly) {
      q = q.where('availability.online', isEqualTo: true);
    }
    q = q.orderBy('rating.avg', descending: true).limit(limit);
    if (startAfter != null) {
      q = q.startAfterDocument(startAfter);
    }
    final snap = await q.get();
    final workers = snap.docs.map(WorkerModel.fromFirestore).toList();
    final last = snap.docs.isNotEmpty ? snap.docs.last : null;
    return (workers: workers, lastDoc: last);
  }

  /// Prefix search on workers by nameLower (limit 10).
  Future<List<WorkerModel>> searchWorkersByNamePrefix(
    String prefix, {
    int limit = 10,
  }) async {
    final lower = prefix.trim().toLowerCase();
    if (lower.length < 2) return const [];
    try {
      final snap = await _col
          .where('verification.status', isEqualTo: 'approved')
          .limit(50)
          .get();
      return snap.docs
          .map(WorkerModel.fromFirestore)
          .where((w) {
            final haystack = [
              w.fullName.toLowerCase(),
              w.nameLower.toLowerCase(),
              w.primaryCategoryId.toLowerCase(),
              ...w.skills.map((s) => s.toLowerCase()),
              w.city.toLowerCase(),
            ].join(' ');
            return haystack.contains(lower);
          })
          .take(limit)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Geohash range query for Map Search (max 30 approved workers),
  /// with index-safe fallbacks so nearby workers always load.
  Future<List<WorkerModel>> queryNearbyApprovedWorkers({
    required String geohashPrefix,
    int limit = 30,
  }) async {
    if (geohashPrefix.trim().isNotEmpty) {
      try {
        final p = geohashPrefix.trim();
        final snap = await _col
            .where('verification.status', isEqualTo: 'approved')
            .where('availability.online', isEqualTo: true)
            .where('location.geohash', isGreaterThanOrEqualTo: p)
            .where('location.geohash', isLessThanOrEqualTo: '$p\uf8ff')
            .limit(limit)
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs.map(WorkerModel.fromFirestore).toList();
        }
      } catch (_) {
        // Composite index may not exist yet; fall back below.
      }
    }

    try {
      final snap = await _col
          .where('verification.status', isEqualTo: 'approved')
          .limit(limit)
          .get();
      if (snap.docs.isNotEmpty) {
        return snap.docs.map(WorkerModel.fromFirestore).toList();
      }
    } catch (_) {}

    try {
      final snap = await _col.limit(limit).get();
      final all = snap.docs.map(WorkerModel.fromFirestore).toList();
      final verified = all.where((w) => w.isVerified).toList();
      return verified.isNotEmpty ? verified : all;
    } catch (_) {
      return const [];
    }
  }

  static final Map<String, String> _clientNameCache = {};

  Future<void> enrichReviewClientNames(List<Map<String, dynamic>> reviews) async {
    for (final r in reviews) {
      String? name = (r['clientName'] ??
              r['customerName'] ??
              r['userName'] ??
              r['name'] ??
              r['fromName'])
          ?.toString()
          .trim();
      if ((name == null ||
              name.isEmpty ||
              name.toLowerCase() == 'verified client') &&
          r['fromUid'] != null) {
        final fromUid = r['fromUid'].toString().trim();
        if (fromUid.isNotEmpty) {
          if (_clientNameCache.containsKey(fromUid)) {
            name = _clientNameCache[fromUid];
          } else {
            try {
              final uSnap = await _db.collection('users').doc(fromUid).get();
              if (uSnap.exists) {
                final uData = uSnap.data();
                name = (uData?['name'] ?? uData?['fullName'])?.toString().trim();
              }
              if ((name == null || name.isEmpty) && r['bookingId'] != null) {
                final bSnap = await _db
                    .collection('bookings')
                    .doc(r['bookingId'].toString())
                    .get();
                if (bSnap.exists) {
                  final bData = bSnap.data();
                  name = (bData?['clientName'] ?? bData?['customerName'])
                      ?.toString()
                      .trim();
                }
              }
              if (name != null && name.isNotEmpty) {
                _clientNameCache[fromUid] = name;
              }
            } catch (_) {}
          }
        }
      }
      if (name != null && name.isNotEmpty) {
        r['clientName'] = name;
        r['customerName'] = name;
      }
    }
  }

  Future<void> _enrichReviewClientNames(List<Map<String, dynamic>> reviews) =>
      enrichReviewClientNames(reviews);

  /// Paginated reviews for a worker (latest 10, with startAfter cursor).
  Future<({List<Map<String, dynamic>> reviews, DocumentSnapshot? lastDoc})>
      fetchWorkerReviews(
    String workerId, {
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query q = _db
          .collection('reviews')
          .where('toUid', isEqualTo: workerId)
          .where('direction', isEqualTo: 'client_to_worker')
          .orderBy('createdAt', descending: true)
          .limit(limit);
      if (startAfter != null) {
        q = q.startAfterDocument(startAfter);
      }
      final snap = await q.get();
      final reviews = snap.docs
          .map((d) => {'id': d.id, ...(d.data() as Map<String, dynamic>)})
          .toList();
      await _enrichReviewClientNames(reviews);
      final last = snap.docs.isNotEmpty ? snap.docs.last : null;
      return (reviews: reviews, lastDoc: last);
    } catch (_) {
      try {
        final fallbackSnap = await _db
            .collection('reviews')
            .where('toUid', isEqualTo: workerId)
            .limit(30)
            .get();
        final reviews = fallbackSnap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .where((r) => (r['direction'] ?? 'client_to_worker') == 'client_to_worker')
            .toList();
        reviews.sort((a, b) {
          final aTs = a['createdAt'] as Timestamp?;
          final bTs = b['createdAt'] as Timestamp?;
          if (aTs == null && bTs == null) return 0;
          if (aTs == null) return 1;
          if (bTs == null) return -1;
          return bTs.compareTo(aTs);
        });
        final paged = reviews.take(limit).toList();
        await _enrichReviewClientNames(paged);
        return (reviews: paged, lastDoc: null);
      } catch (_) {
        return (reviews: const <Map<String, dynamic>>[], lastDoc: null);
      }
    }
  }

  /// Resolves the exact unfinished onboarding route for a worker
  static String resolveOnboardingRoute(WorkerModel? worker) {
    if (worker == null) {
      return AppRoutes.workerStep1;
    }
    final step = (worker.onboarding?['step'] as String?)?.toLowerCase();
    final isUnskilled = worker.type == 'unskilled' ||
        isHouseholdCategory(worker.primaryCategoryId);
    if (step == 'done' ||
        step == 'verification' ||
        (isUnskilled && worker.fullName.isNotEmpty) ||
        worker.isVerified ||
        (worker.verification != null &&
            worker.verification!['status'] != 'draft')) {
      return AppRoutes.workerMainShell;
    }
    switch (step) {
      case 'category':
        return AppRoutes.workerStep1;
      case 'description':
        return AppRoutes.workerStep2;
      case 'portfolio':
        return AppRoutes.workerStep3;
      case 'preview':
        return AppRoutes.workerStep4;
      case 'verification':
        return AppRoutes.workerVerification;
      default:
        if (worker.categoryIds.isNotEmpty || worker.primaryCategoryId.isNotEmpty) {
          if (worker.fullName.isNotEmpty) {
            if (worker.portfolio.isNotEmpty) {
              return AppRoutes.workerStep4;
            }
            return AppRoutes.workerStep3;
          }
          return AppRoutes.workerStep2;
        }
        return AppRoutes.workerStep1;
    }
  }

  Future<void> updateAvailability(String uid, bool isAvailable) async {
    await toggleOnlineStatus(uid, isAvailable);
  }

  Future<void> updateRating(String uid, double newRating, int totalJobs) async {
    await _col.doc(uid).update({'rating': newRating, 'totalJobs': totalJobs});
  }

  Future<void> savePayoutDetails({
    required String uid,
    required String method,
    required String accountNumber,
    String? accountTitle,
    String? bankName,
  }) async {
    final methodKey = method.toLowerCase().contains('jazz')
        ? 'jazzcash'
        : (method.toLowerCase().contains('easy') ? 'easypaisa' : 'bank');

    final data = <String, dynamic>{
      'preferred': methodKey,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (methodKey == 'jazzcash') {
      data['jazzcash'] = {
        'number': accountNumber,
        'title': accountTitle ?? '',
      };
    } else if (methodKey == 'easypaisa') {
      data['easypaisa'] = {
        'number': accountNumber,
        'title': accountTitle ?? '',
      };
    } else {
      data['bank'] = {
        'iban': accountNumber,
        'title': accountTitle ?? '',
        'bankName': bankName ?? '',
      };
    }

    await _col
        .doc(uid)
        .collection('private')
        .doc('payout')
        .set(data, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getPayoutDetails(String uid) async {
    try {
      final doc = await _col
          .doc(uid)
          .collection('private')
          .doc('payout')
          .get();
      return doc.data();
    } catch (_) {
      return null;
    }
  }

  Future<void> requestAccountDeletion(String uid) async {
    Future<void> deleteSubcollection(CollectionReference col) async {
      try {
        final snap = await col.get();
        if (snap.docs.isEmpty) return;
        final batch = _db.batch();
        for (final doc in snap.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      } catch (_) {}
    }

    // 1. Delete worker subcollections
    await deleteSubcollection(_col.doc(uid).collection('bids'));
    await deleteSubcollection(
        _db.collection('notifications').doc(uid).collection('items'));

    for (final docRef in [
      _col.doc(uid).collection('private').doc('identity'),
      _col.doc(uid).collection('private').doc('payout'),
      _col.doc(uid).collection('verification').doc('status'),
    ]) {
      try {
        await docRef.delete();
      } catch (_) {}
    }

    // 2. Delete wallet, worker, and user documents
    for (final docRef in [
      _db.collection('wallets').doc(uid),
      _col.doc(uid),
      _db.collection('users').doc(uid),
    ]) {
      try {
        await docRef.delete();
      } catch (_) {}
    }

    // 3. Clear local onboarding/location prefs
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('location_completed');
      await prefs.remove('location_completed_$uid');
    } catch (_) {}

    // 4. Delete Firebase Auth account (falls back to signOut if recent login is required)
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null && currentUser.uid == uid) {
      try {
        await currentUser.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login') {
          await FirebaseAuth.instance.signOut();
        } else {
          rethrow;
        }
      }
    }
  }
}
