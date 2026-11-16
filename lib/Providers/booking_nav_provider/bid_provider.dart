import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/model/Worker/onbording/Dashbord/bids%20modal/worker_booking_detail.dart';
import 'package:sahulatgher/model/booking_nav_model/assigning_model.dart';
import 'package:sahulatgher/model/booking_nav_model/bids_model.dart';
import 'package:sahulatgher/model/booking_nav_model/book_tracking.dart';

final allBidsProvider = NotifierProvider<AllBidsNotifier, List<AllBidModel>>(
  AllBidsNotifier.new,
);

class AllBidsNotifier extends Notifier<List<AllBidModel>> {
  @override
  List<AllBidModel> build() {
    return demoBids;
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
  return demoTracking;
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