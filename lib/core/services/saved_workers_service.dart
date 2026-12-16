import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/saved_worker_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final savedWorkersServiceProvider =
    Provider<SavedWorkersService>((ref) => SavedWorkersService());

final savedWorkersStreamProvider =
    StreamProvider.autoDispose<List<SavedWorkerModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.read(savedWorkersServiceProvider).watchSavedWorkers(user.uid);
});

class SavedWorkersService {
  final FirebaseFirestore _db;
  SavedWorkersService([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference _col(String uid) =>
      _db.collection('users').doc(uid).collection('savedWorkers');

  Stream<List<SavedWorkerModel>> watchSavedWorkers(
    String uid, {
    int limit = 20,
  }) {
    return _col(uid)
        .orderBy('savedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(SavedWorkerModel.fromFirestore).toList());
  }

  Future<bool> isSaved(String uid, String workerId) async {
    if (uid.isEmpty || workerId.isEmpty) return false;
    final doc = await _col(uid).doc(workerId).get();
    return doc.exists;
  }

  Future<bool> toggleSaveWorker(String uid, SavedWorkerModel worker) async {
    if (uid.isEmpty || worker.workerId.isEmpty) return false;
    final ref = _col(uid).doc(worker.workerId);
    final doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
      return false;
    } else {
      await ref.set(worker.toFirestore());
      return true;
    }
  }

  Future<void> removeSavedWorker(String uid, String workerId) async {
    if (uid.isEmpty || workerId.isEmpty) return;
    await _col(uid).doc(workerId).delete();
  }
}
