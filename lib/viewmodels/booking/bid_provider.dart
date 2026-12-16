import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/bids/worker_booking_detail.dart';
import 'package:sahulatgher/models/booking/assigning_model.dart';
import 'package:sahulatgher/models/booking/bids_model.dart';
import 'package:sahulatgher/models/booking/book_tracking.dart';

final allBidsProvider = NotifierProvider<AllBidsNotifier, List<AllBidModel>>(
  AllBidsNotifier.new,
);

class AllBidsNotifier extends Notifier<List<AllBidModel>> {
  @override
  List<AllBidModel> build() {
    return const [];
  }

  void updateBidStatus(int index, String status) {
    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) state[i].copyWith(status: status) else state[i],
    ];
  }
}

// BookTracking Provider

final bookingTrackingProvider = Provider<BookingTrackingModel>((ref) {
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
});

// WorkerasignProvider

final workerAssignedProvider = Provider<WorkerAssignedModel>((ref) {
  return workerAssignedData;
});

// workerBidsProvider


final workerBookingDetailProvider =
    Provider<WorkerBookingDetailModel>((ref) {
  return const WorkerBookingDetailModel(
    bookingId: '1234',
    customerName: 'Ahmed Khan',
    urduCustomerName: 'احمد خان',
    customerPhone: '+92 300 1234567',
    location: 'DHA Phase 5, Lahore',
    urduLocation: 'ڈی ایچ اے فیز 5، لاہور',
    service: 'Electrician — Wiring Repair',
    urduService: 'الیکٹریشن — وائرنگ مرمت',
    scheduledTime: 'Today, 3:00 PM',
    urduScheduledTime: 'آج، سہ پہر 3:00 بجے',
    agreedPrice: 'Rs 3,500',
    timeline: [
      WorkerBookingTimelineModel(
        time: '01:15\nPM',
        label: 'Job request accepted',
        urduLabel: 'کام کی درخواست منظور ہو گئی',
        hasConnector: true,
      ),
      WorkerBookingTimelineModel(
        time: '02:30\nPM',
        label: 'Worker is on the way',
        urduLabel: 'کاریگر راستے میں ہے',
        hasConnector: false,
      ),
    ],
  );
});