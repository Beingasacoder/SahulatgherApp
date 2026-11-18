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
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ReviewModel.fromFirestore).toList());
  }
}
