import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/booking/my_booking_model.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';

final myBookingProvider =
    NotifierProvider<MyBookingNotifier, int>(
  MyBookingNotifier.new,
);

class MyBookingNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void changeTab(int index) {
    state = index;
  }
}

final filteredBookingsProvider = Provider<List<MyBookingModel>>((ref) {
  final selectedTab = ref.watch(myBookingProvider);
  final clientBookingsAsync = ref.watch(clientBookingsProvider);

  final List<MyBookingModel> allBookings = clientBookingsAsync.maybeWhen(
    data: (bookings) {
      if (bookings.isNotEmpty) {
        return bookings.map((b) {
          final isPending = b.status == BookingStatus.pending;
          final isOngoing = b.status == BookingStatus.inProgress || b.status == BookingStatus.confirmed;
          final isCompleted = b.status == BookingStatus.completed;
          final statusStr = isPending
              ? 'Pending'
              : isOngoing
                  ? 'Ongoing'
                  : isCompleted
                      ? 'Completed'
                      : 'Cancelled';
          final urduStatusStr = isPending
              ? 'زیر التواء'
              : isOngoing
                  ? 'جاری ہے'
                  : isCompleted
                      ? 'مکمل'
                      : 'منسوخ';

          final workerName = b.workerName ?? 'Sahulat Worker';
          final initials = workerName.trim().isNotEmpty
              ? workerName.trim().split(' ').map((p) => p.isNotEmpty ? p[0].toUpperCase() : '').take(2).join()
              : 'SW';

          return MyBookingModel(
            title: b.service.isNotEmpty ? b.service : 'General Service',
            urduTitle: b.service.isNotEmpty ? b.service : 'عام سروس',
            name: workerName,
            initial: initials.isEmpty ? 'SW' : initials,
            date: b.date,
            urduDate: b.date,
            time: b.time,
            location: b.address.isNotEmpty ? b.address : 'Lahore',
            urduLocation: b.address.isNotEmpty ? b.address : 'لاہور',
            status: statusStr,
            urduStatus: urduStatusStr,
          );
        }).toList();
      }
      return demoBookings;
    },
    orElse: () => demoBookings,
  );

  if (selectedTab == 0) {
    return allBookings
        .where((booking) => booking.status == 'Pending')
        .toList();
  }

  if (selectedTab == 1) {
    return allBookings
        .where((booking) => booking.status == 'Ongoing')
        .toList();
  }

  return allBookings;
});

