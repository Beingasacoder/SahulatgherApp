import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class JobService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('jobs');

  Future<String> createJob({
    required String clientId,
    required String clientName,
    required String category,
    required String title,
    required String description,
    String budget = 'Negotiable',
    String location = 'Lahore, Pakistan',
    List<String>? photos,
  }) async {
    final doc = await _col.add({
      'clientId': clientId,
      'clientName': clientName,
      'category': category,
      'title': title,
      'description': description,
      'budget': budget,
      'location': location,
      'status': 'Pending',
      'photos': photos ?? [],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Stream<List<Map<String, dynamic>>> clientJobs(String clientId) {
    return _col
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
              .toList();
          list.sort((a, b) {
            final aTime = a['createdAt'] as Timestamp?;
            final bTime = b['createdAt'] as Timestamp?;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
          return list;
        });
  }
}

final jobServiceProvider = Provider<JobService>((ref) {
  return JobService();
});
