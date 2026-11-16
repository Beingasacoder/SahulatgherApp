import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/model/profile_nav/adress_profile.dart';
import 'package:sahulatgher/model/profile_nav/camplain.dart';
import 'package:sahulatgher/model/profile_nav/help_profile_mode.dart';
import 'package:sahulatgher/model/profile_nav/home_peofile.dart';
import 'package:sahulatgher/model/profile_nav/notifecation_model.dart';
import 'package:sahulatgher/model/profile_nav/payment_model.dart';
import 'package:sahulatgher/model/profile_nav/payment_status_model.dart';
import 'package:sahulatgher/model/profile_nav/profile_edit.dart';
import 'package:sahulatgher/model/profile_nav/recipet_mode.dart';

final profileMenuProvider = Provider<List<ProfileMenuModel>>((ref) {
  return profileMenuItems;
});

// Edit profile provider

final selectedCityProvider = NotifierProvider<SelectedCityNotifier, String>(
  SelectedCityNotifier.new,
);

class SelectedCityNotifier extends Notifier<String> {
  @override
  String build() => profileCities.first;

  void changeCity(String city) {
    state = city;
  }
}

// Adress edit provider




final addressProvider =
    NotifierProvider<AddressNotifier, List<AddressModel>>(
  AddressNotifier.new,
);

class AddressNotifier extends Notifier<List<AddressModel>> {
  @override
  List<AddressModel> build() {
    return demoAddresses;
  }

  void deleteAddress(int index) {
    if (index < 0 || index >= state.length) return;

    state = [
      for (int i = 0; i < state.length; i++)
        if (i != index) state[i],
    ];
  }
}

final selectedAddressProvider = NotifierProvider<SelectedAddressNotifier, int>(
  SelectedAddressNotifier.new,
);

class SelectedAddressNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void selectAddress(int index) {
    state = index;
  }

  void adjustAfterDelete(int deletedIndex, int remainingLength) {
    if (remainingLength == 0) {
      state = -1;
    } else if (state == deletedIndex) {
      state = 0;
    } else if (state > deletedIndex) {
      state--;
    }
  }
}

// paymentmethod provider

final paymentProvider =
    NotifierProvider<PaymentNotifier, int>(PaymentNotifier.new);

class PaymentNotifier extends Notifier<int> {
  @override
  int build() => 1;

  void selectMethod(int index) {
    if (index >= 0 && index < paymentMethods.length) {
      state = index;
    }
  }
}

// status provider

final paymentStatusProvider = Provider<PaymentStatusModel>((ref) {
  return paymentStatusData;
});

// recipt provider


final receiptProvider = Provider<ReceiptModel>((ref) {
  return receiptData;
});

// Notifecation provider

final notificationProvider =
    NotifierProvider<NotificationNotifier, List<NotificationModel>>(
  NotificationNotifier.new,
);

class NotificationNotifier extends Notifier<List<NotificationModel>> {
  @override
  List<NotificationModel> build() {
    return demoNotifications;
  }

  // Mark one notification as read
  void markAsRead(int index) {
    if (index < 0 || index >= state.length) return;

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) state[i].copyWith(isUnread: false) else state[i],
    ];
  }

  // Mark all notifications as read
  void markAllAsRead() {
    state = [
      for (final item in state) item.copyWith(isUnread: false),
    ];
  }

  // Delete notification
  void deleteNotification(int index) {
    if (index < 0 || index >= state.length) return;

    state = [
      for (int i = 0; i < state.length; i++)
        if (i != index) state[i],
    ];
  }
}

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationProvider);

  return notifications.where((item) => item.isUnread).length;
});

// Help Provider

final helpSupportProvider = Provider<List<HelpSupportModel>>((ref) {
  return supportOptions;
});

// complain provider


class ComplaintFormState {
  final String selectedBooking;
  final int selectedIssue;

  const ComplaintFormState({
    required this.selectedBooking,
    required this.selectedIssue,
  });

  ComplaintFormState copyWith({
    String? selectedBooking,
    int? selectedIssue,
  }) {
    return ComplaintFormState(
      selectedBooking: selectedBooking ?? this.selectedBooking,
      selectedIssue: selectedIssue ?? this.selectedIssue,
    );
  }
}

class ComplaintNotifier extends Notifier<ComplaintFormState> {
  @override
  ComplaintFormState build() {
    return ComplaintFormState(
      selectedBooking: complaintBookings.first.title,
      selectedIssue: 0,
    );
  }

  void selectBooking(String booking) {
    state = state.copyWith(selectedBooking: booking);
  }

  void selectIssue(int index) {
    state = state.copyWith(selectedIssue: index);
  }

  void resetForm() {
    state = ComplaintFormState(
      selectedBooking: complaintBookings.first.title,
      selectedIssue: 0,
    );
  }
}

final complaintProvider =
    NotifierProvider<ComplaintNotifier, ComplaintFormState>(
  ComplaintNotifier.new,
);

final complaintBookingsProvider = Provider<List<ComplaintModel>>((ref) {
  return complaintBookings;
});

final complaintIssuesProvider = Provider<List<ComplaintModel>>((ref) {
  return complaintIssues;
});

