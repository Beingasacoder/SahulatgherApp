import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/review_model.dart';

class ReviewService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('reviews');

  Future<void> submitReview(ReviewModel review) async {
    final docId = review.bookingId.isNotEmpty
        ? '${review.bookingId}_client_to_worker'
        : _col.doc().id;
    final revRef = _col.doc(docId);
    final workerRef = _db.collection('workers').doc(review.workerId);

    await _db.runTransaction((tx) async {
      final wSnap =
          review.workerId.isNotEmpty ? await tx.get(workerRef) : null;

      tx.set(revRef, {
        if (review.bookingId.isNotEmpty) 'bookingId': review.bookingId,
        'fromUid': review.clientId,
        'toUid': review.workerId,
        'direction': 'client_to_worker',
        'rating': review.rating,
        'text': review.comment,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (wSnap != null && wSnap.exists) {
        final wData = wSnap.data() ?? {};
        final rMap = wData['rating'] is Map
            ? Map<String, dynamic>.from(wData['rating'] as Map)
            : <String, dynamic>{};
        final oldSum = (rMap['sum'] as num?)?.toDouble() ?? 0.0;
        final oldCount = (rMap['count'] as num?)?.toInt() ?? 0;
        final newSum = oldSum + review.rating;
        final newCount = oldCount + 1;
        final newAvg = double.parse((newSum / newCount).toStringAsFixed(2));
        tx.update(workerRef, {
          'rating': {'sum': newSum, 'count': newCount, 'avg': newAvg},
        });
      }
    });
  }

  Stream<List<ReviewModel>> reviewsForWorker(String workerId) {
    return _col
        .where('workerId', isEqualTo: workerId)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(ReviewModel.fromFirestore).toList();
          list.sort((a, b) {
            final aTime = a.createdAt;
            final bTime = b.createdAt;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
          return list;
        });
  }
}
