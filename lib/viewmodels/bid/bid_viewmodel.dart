import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/bid_service.dart';
import 'package:sahulatgher/models/firebase/bid_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';

final bidServiceProvider = Provider<BidService>((ref) => BidService());

// Bids for a booking (client views)
final bidsForBookingProvider = StreamProvider.family<List<BidModel>, String>((ref, bookingId) {
  return ref.read(bidServiceProvider).bidsForBooking(bookingId);
});

// Worker's own bids
final myBidsProvider = StreamProvider<List<BidModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value([]);
  return ref.read(bidServiceProvider).workerBids(user.uid);
});

class BidState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSubmitted;

  const BidState({this.isLoading = false, this.errorMessage, this.isSubmitted = false});
  BidState copyWith({bool? isLoading, String? errorMessage, bool? isSubmitted}) =>
    BidState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, isSubmitted: isSubmitted ?? this.isSubmitted);
}

class BidViewModel extends Notifier<BidState> {
  @override
  BidState build() => const BidState();

  Future<void> submitBid({
    required String bookingId,
    required String workerName,
    required double amount,
    required String timeSlot,
    required String description,
    double? workerRating,
    int? workerTotalJobs,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = ref.read(firebaseUserProvider).value;
      if (user == null) throw Exception('Not logged in');

      final bid = BidModel(
        id: '',
        bookingId: bookingId,
        workerId: user.uid,
        workerName: workerName,
        amount: amount,
        timeSlot: timeSlot,
        description: description,
        workerRating: workerRating,
        workerTotalJobs: workerTotalJobs,
      );
      await ref.read(bidServiceProvider).submitBid(bid);
      state = state.copyWith(isLoading: false, isSubmitted: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> acceptBid(String bidId, String bookingId, String workerId, String workerName) async {
    state = state.copyWith(isLoading: true);
    try {
      await ref.read(bidServiceProvider).acceptBid(bidId);
      await ref.read(bookingServiceProvider).assignWorker(bookingId, workerId, workerName);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> rejectBid(String bidId) async {
    try {
      await ref.read(bidServiceProvider).rejectBid(bidId);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}

final bidViewModelProvider = NotifierProvider<BidViewModel, BidState>(BidViewModel.new);
