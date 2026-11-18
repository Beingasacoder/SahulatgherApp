import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/review_service.dart';
import 'package:sahulatgher/models/firebase/review_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final reviewServiceProvider = Provider<ReviewService>((ref) => ReviewService());

// Reviews for a worker
final workerReviewsProvider = StreamProvider.family<List<ReviewModel>, String>((ref, workerId) {
  return ref.read(reviewServiceProvider).reviewsForWorker(workerId);
});

class ReviewState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSubmitted;

  const ReviewState({this.isLoading = false, this.errorMessage, this.isSubmitted = false});
  ReviewState copyWith({bool? isLoading, String? errorMessage, bool? isSubmitted}) =>
    ReviewState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, isSubmitted: isSubmitted ?? this.isSubmitted);
}

class ReviewViewModel extends Notifier<ReviewState> {
  @override
  ReviewState build() => const ReviewState();

  Future<void> submitReview({
    required String bookingId,
    required String workerId,
    required String clientName,
    required double rating,
    required String comment,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = ref.read(firebaseUserProvider).value;
      if (user == null) throw Exception('Not logged in');

      await ref.read(reviewServiceProvider).submitReview(ReviewModel(
        id: '',
        bookingId: bookingId,
        clientId: user.uid,
        workerId: workerId,
        clientName: clientName,
        rating: rating,
        comment: comment,
      ));
      state = state.copyWith(isLoading: false, isSubmitted: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final reviewViewModelProvider = NotifierProvider<ReviewViewModel, ReviewState>(ReviewViewModel.new);
