import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  Future<void> updateAvailability(String uid, bool isAvailable) async {
    await _col.doc(uid).update({'isAvailable': isAvailable});
  }

  Future<void> updateRating(String uid, double newRating, int totalJobs) async {
    await _col.doc(uid).update({'rating': newRating, 'totalJobs': totalJobs});
  }
}
