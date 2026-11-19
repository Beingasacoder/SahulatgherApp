import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/review_model.dart';

class ReviewService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('reviews');

  Future<void> submitReview(ReviewModel review) async {
    await _col.add(review.toFirestore());
    // Update worker's average rating
    final workerReviews =
        await _col.where('workerId', isEqualTo: review.workerId).get();
    final ratings = workerReviews.docs
        .map((d) => (d.data() as Map)['rating'] as num)
        .toList();
    if (ratings.isNotEmpty) {
      final avg = ratings.reduce((a, b) => a + b) / ratings.length;
      await _db.collection('workers').doc(review.workerId).update({
        'rating': avg,
        'totalJobs': ratings.length,
      });
    }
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
