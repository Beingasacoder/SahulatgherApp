import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/model/booking_nav_model/my_booking_model.dart';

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

  if (selectedTab == 0) {
    return demoBookings
        .where((booking) => booking.status == 'Pending')
        .toList();
  }

  if (selectedTab == 1) {
    return demoBookings
        .where((booking) => booking.status == 'Ongoing')
        .toList();
  }

  return demoBookings;
});
