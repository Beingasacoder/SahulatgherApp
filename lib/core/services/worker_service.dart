import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dart_geohash/dart_geohash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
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
      'availability.online': isOnline,
      'availability.isOnline': isOnline,
      'availability.updatedAt': FieldValue.serverTimestamp(),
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

  /// Resolves the exact unfinished onboarding route for a worker
  static String resolveOnboardingRoute(WorkerModel? worker) {
    if (worker == null) {
      return AppRoutes.workerStep1;
    }
    final step = (worker.onboarding?['step'] as String?)?.toLowerCase();
    if (step == 'done' ||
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
}
