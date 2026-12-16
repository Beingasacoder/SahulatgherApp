import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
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

final addressProvider = NotifierProvider<AddressNotifier, List<AddressModel>>(
  AddressNotifier.new,
);

class AddressNotifier extends Notifier<List<AddressModel>> {
  @override
  List<AddressModel> build() {
    return const [];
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
  String _formatRelativeTime(DateTime? dt, bool isUrdu) {
    if (dt == null) return isUrdu ? 'ابھی' : 'Just now';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return isUrdu ? 'ابھی' : 'Just now';
    if (diff.inMinutes < 60) {
      return isUrdu ? '${diff.inMinutes} منٹ پہلے' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return isUrdu ? '${diff.inHours} گھنٹے پہلے' : '${diff.inHours}h ago';
    }
    if (diff.inDays == 1) return isUrdu ? 'کل' : 'Yesterday';
    return isUrdu ? '${diff.inDays} دن پہلے' : '${diff.inDays}d ago';
  }

  ({String titleEn, String titleUr, String bodyEn, String bodyUr})
      _resolveLocalizedTexts({
    required String type,
    required String rawTitle,
    required String rawBody,
    String? rawUrduTitle,
    String? rawUrduBody,
  }) {
    final lowerType = type.toLowerCase();
    final lowerTitle = rawTitle.toLowerCase();

    if (lowerType.contains('bid') ||
        lowerTitle.contains('بولی') ||
        lowerTitle.contains('bid')) {
      return (
        titleEn: 'New Bid Received!',
        titleUr: 'نئی بولی موصول ہوئی!',
        bodyEn: 'A worker has submitted a bid on your job request.',
        bodyUr: 'ایک کاریگر نے آپ کے کام پر بولی لگائی ہے۔',
      );
    }

    if (lowerType.contains('booking') ||
        lowerTitle.contains('بکنگ') ||
        lowerTitle.contains('booking')) {
      if (lowerTitle.contains('منسوخ') || lowerTitle.contains('cancel')) {
        return (
          titleEn: 'Booking Cancelled',
          titleUr: 'بکنگ منسوخ ہو گئی',
          bodyEn: 'Your booking has been cancelled.',
          bodyUr: 'آپ کی بکنگ منسوخ کر دی گئی ہے۔',
        );
      }
      return (
        titleEn: 'Booking Update',
        titleUr: 'بکنگ کی تفصیلات',
        bodyEn: 'Your service booking status has been updated.',
        bodyUr: 'آپ کی بکنگ کا سٹیٹس تبدیل ہوا ہے۔',
      );
    }

    if (lowerType.contains('payment') ||
        lowerTitle.contains('ادائیگی') ||
        lowerTitle.contains('payment')) {
      return (
        titleEn: 'Payment Update',
        titleUr: 'ادائیگی کی تفصیلات',
        bodyEn: 'Payment transaction completed successfully.',
        bodyUr: 'ادائیگی کا عمل کامیابی سے مکمل ہو گیا ہے۔',
      );
    }

    if (lowerType.contains('review') ||
        lowerTitle.contains('ریٹنگ') ||
        lowerTitle.contains('review')) {
      return (
        titleEn: 'Share Your Review',
        titleUr: 'اپنی رائے شیئر کریں',
        bodyEn: 'Please rate your experience with the service worker.',
        bodyUr: 'برائے مہربانی کاریگر کے کام پر اپنی قیمتی رائے دیں۔',
      );
    }

    if (lowerTitle.contains('مکمل') || lowerTitle.contains('complete')) {
      return (
        titleEn: 'Work Completed!',
        titleUr: 'کام مکمل ہو گیا!',
        bodyEn: 'Worker has marked the service as completed. Please confirm.',
        bodyUr:
            'کاریگر نے کام مکمل کر لیا ہے۔ برائے مہربانی جائزہ لے کر تصدیق کریں۔',
      );
    }

    if (rawUrduTitle != null && rawUrduTitle.trim().isNotEmpty) {
      final isUrduTitle = RegExp(r'[\u0600-\u06FF]').hasMatch(rawTitle);
      return (
        titleEn: isUrduTitle ? 'Notification' : rawTitle,
        titleUr: rawUrduTitle.trim(),
        bodyEn: isUrduTitle ? 'You have a new update.' : rawBody,
        bodyUr: (rawUrduBody != null && rawUrduBody.trim().isNotEmpty)
            ? rawUrduBody.trim()
            : (isUrduTitle ? rawBody : 'آپ کے پاس نیا نوٹیفکیشن ہے۔'),
      );
    }

    final isUrduText = RegExp(r'[\u0600-\u06FF]').hasMatch(rawTitle);
    return (
      titleEn: isUrduText ? 'Notification' : rawTitle,
      titleUr: isUrduText ? rawTitle : 'نوٹیفکیشن',
      bodyEn: isUrduText ? 'You have a new update.' : rawBody,
      bodyUr: isUrduText ? rawBody : 'آپ کے پاس نیا نوٹیفکیشن ہے۔',
    );
  }

  @override
  List<NotificationModel> build() {
    final fbNotifsAsync = ref.watch(notificationsProvider);
    return fbNotifsAsync.maybeWhen(
      data: (fbNotifs) {
        return fbNotifs.map((n) {
          IconData icon = Icons.notifications_outlined;
          Color iconColor = AppColors.navy;
          Color iconBg = const Color(0xFFF0F4F8);

          if (n.type.contains('booking')) {
            icon = Icons.calendar_today_outlined;
            iconColor = AppColors.green;
            iconBg = const Color(0xFFE4F5EB);
          } else if (n.type.toLowerCase().contains('bid')) {
            icon = Icons.local_offer_outlined;
            iconColor = AppColors.orange;
            iconBg = const Color(0xFFFFF3DE);
          } else if (n.type.contains('payment') || n.type.contains('refund')) {
            icon = Icons.payments_outlined;
            iconColor = AppColors.green;
            iconBg = const Color(0xFFE4F5EB);
          } else if (n.type.contains('Message')) {
            icon = Icons.chat_bubble_outline;
            iconColor = AppColors.navy;
            iconBg = const Color(0xFFE8EEF5);
          } else if (n.type.contains('dispute')) {
            icon = Icons.report_problem_outlined;
            iconColor = Colors.red;
            iconBg = const Color(0xFFFDE3E3);
          }

          final localized = _resolveLocalizedTexts(
            type: n.type,
            rawTitle: n.title,
            rawBody: n.body,
            rawUrduTitle: n.urduTitle,
            rawUrduBody: n.urduBody,
          );

          return NotificationModel(
            id: n.id,
            type: n.type,
            refId: n.refId,
            title: localized.titleEn,
            urduTitle: localized.titleUr,
            message: localized.bodyEn,
            urduMessage: localized.bodyUr,
            time: _formatRelativeTime(n.createdAt?.toDate(), false),
            urduTime: _formatRelativeTime(n.createdAt?.toDate(), true),
            icon: icon,
            iconColor: iconColor,
            iconBg: iconBg,
            isUnread: !n.isRead,
          );
        }).toList();
      },
      orElse: () => const [],
    );
  }

  // Mark one notification as read
  void markAsRead(int index) {
    if (index < 0 || index >= state.length) return;
    final target = state[index];

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == index) state[i].copyWith(isUnread: false) else state[i],
    ];

    if (target.id != null && target.id!.isNotEmpty) {
      ref.read(notificationViewModelProvider.notifier).markRead(target.id!);
    }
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
    final target = state[index];

    state = [
      for (int i = 0; i < state.length; i++)
        if (i != index) state[i],
    ];

    final user = ref.read(firebaseUserProvider).value;
    if (user != null && target.id != null && target.id!.isNotEmpty) {
      ref
          .read(notificationServiceProvider)
          .deleteNotification(user.uid, target.id!);
    }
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
