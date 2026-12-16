import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/models/booking/book_tracking.dart';

class BookTrackingNotifier extends Notifier<BookingTrackingModel> {
  @override
  BookingTrackingModel build() {
    return const BookingTrackingModel(
      bookingId: '',
      workerName: '',
      workerCategory: '',
      workerUrduCategory: '',
      workerRating: '0.0',
      workerImage: '',
      workerPhone: '',
      workerLocation: LatLng(31.5204, 74.3587),
      customerLocation: LatLng(31.5204, 74.3587),
      currentStep: 0,
      estimatedTime: '20 mins',
    );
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
