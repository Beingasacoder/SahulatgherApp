import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/booking/book_tracking.dart';

class BookTrackingNotifier extends Notifier<BookingTrackingModel> {
  @override
  BookingTrackingModel build() {
    return demoTracking;
  }

  void setBookingId(String id) {
    if (id.trim().isNotEmpty) {
      state = state.copyWith(bookingId: id.trim());
    }
  }

  void updateStep(int step) {
    if (step >= 0 && step <= 4) {
      state = state.copyWith(currentStep: step);
    }
  }

  void setEstimatedTime(String time) {
    state = state.copyWith(estimatedTime: time);
  }

  void setWorker({
    required String name,
    required String category,
    String? urduCategory,
    String? rating,
    String? phone,
  }) {
    state = state.copyWith(
      workerName: name,
      workerCategory: category,
      workerUrduCategory: urduCategory ?? category,
      workerRating: rating ?? state.workerRating,
      workerPhone: phone ?? state.workerPhone,
    );
  }
}

final bookTrackingProvider =
    NotifierProvider<BookTrackingNotifier, BookingTrackingModel>(
  BookTrackingNotifier.new,
);
