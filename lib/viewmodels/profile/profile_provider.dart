import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/notification/notification_viewmodel.dart';
import 'package:sahulatgher/models/profile/adress_profile.dart';
import 'package:sahulatgher/models/profile/camplain.dart';
import 'package:sahulatgher/models/profile/help_profile_mode.dart';
import 'package:sahulatgher/models/profile/home_peofile.dart';
import 'package:sahulatgher/models/profile/notifecation_model.dart';
import 'package:sahulatgher/models/profile/payment_model.dart';
import 'package:sahulatgher/models/profile/payment_status_model.dart';
import 'package:sahulatgher/models/profile/profile_edit.dart';
import 'package:sahulatgher/models/profile/recipet_mode.dart';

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
    final fbNotifsAsync = ref.watch(notificationsProvider);
    return fbNotifsAsync.maybeWhen(
      data: (fbNotifs) {
        if (fbNotifs.isNotEmpty) {
          return fbNotifs.map((n) {
            IconData icon = Icons.notifications_outlined;
            Color iconColor = AppColors.navy;
            Color iconBg = const Color(0xFFF0F4F8);

            if (n.type == 'booking') {
              icon = Icons.calendar_today_outlined;
              iconColor = AppColors.green;
              iconBg = const Color(0xFFE4F5EB);
            } else if (n.type == 'bid') {
              icon = Icons.local_offer_outlined;
              iconColor = AppColors.orange;
              iconBg = const Color(0xFFFFF3DE);
            }

            return NotificationModel(
              title: n.title,
              message: n.body,
              time: 'Recent',
              icon: icon,
              iconColor: iconColor,
              iconBg: iconBg,
              isUnread: !n.isRead,
            );
          }).toList();
        }
        return demoNotifications;
      },
      orElse: () => demoNotifications,
    );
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
    ref.read(notificationViewModelProvider.notifier).markAllRead();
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

