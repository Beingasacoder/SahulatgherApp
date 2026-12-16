import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/notification/notification_viewmodel.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/active_job.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/chat/worker_chat_massages.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_avalability.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_big.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_detail.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_notifecation.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_profile.dart';

class WorkerBidsState {
  final int selectedFilter;
  final List<WorkerBidModel> bids;

  const WorkerBidsState({this.selectedFilter = 0, this.bids = const []});

  WorkerBidsState copyWith({int? selectedFilter, List<WorkerBidModel>? bids}) {
    return WorkerBidsState(
      selectedFilter: selectedFilter ?? this.selectedFilter,
      bids: bids ?? this.bids,
    );
  }

  List<WorkerBidModel> get filteredBids {
    final status = switch (selectedFilter) {
      0 => WorkerBidStatus.newBid,
      1 => WorkerBidStatus.accepted,
      _ => WorkerBidStatus.rejected,
    };

    return bids.where((bid) => bid.status == status).toList();
  }

  int get totalBids => bids.length;

  int get acceptedBids =>
      bids.where((bid) => bid.status == WorkerBidStatus.accepted).length;

  int get pendingBids =>
      bids.where((bid) => bid.status == WorkerBidStatus.newBid).length;

  int get rejectedBids =>
      bids.where((bid) => bid.status == WorkerBidStatus.rejected).length;
}

class WorkerBidsNotifier extends Notifier<WorkerBidsState> {
  @override
  WorkerBidsState build() {
    return const WorkerBidsState();
  }

  void changeFilter(int index) {
    state = state.copyWith(selectedFilter: index);
  }

  void acceptBid(String id) {
    _updateBidStatus(id, WorkerBidStatus.accepted);
  }

  void rejectBid(String id) {
    _updateBidStatus(id, WorkerBidStatus.rejected);
  }

  void _updateBidStatus(String id, WorkerBidStatus status) {
    final updatedBids = state.bids.map((bid) {
      if (bid.id == id) {
        return bid.copyWith(status: status);
      }
      return bid;
    }).toList();

    state = state.copyWith(bids: updatedBids);

    // Backend sync hook: when connected to Firebase Firestore
    try {
      // FirebaseFirestore.instance.collection('bids').doc(id).update({'status': status.toDbString()});
    } catch (_) {}
  }
}

final workerBidsProvider =
    NotifierProvider<WorkerBidsNotifier, WorkerBidsState>(
  WorkerBidsNotifier.new,
);

// Notifecation provider

class WorkerNotificationNotifier
    extends Notifier<List<WorkerNotificationModel>> {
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
  }) {
    final lowerType = type.toLowerCase();
    final lowerTitle = rawTitle.toLowerCase();

    if (lowerType.contains('bidaccepted') ||
        lowerTitle.contains('منظور') ||
        lowerTitle.contains('accepted')) {
      final match = RegExp(r'\((SB-[^\)]+)\)').firstMatch(rawTitle);
      final numStr = match != null ? ' (${match.group(1)})' : '';
      return (
        titleEn: 'Bid Accepted!$numStr',
        titleUr: 'آپ کی بولی منظور ہو گئی!$numStr',
        bodyEn: 'Customer accepted your bid. Check active jobs.',
        bodyUr: rawBody,
      );
    }

    if (lowerType.contains('directbooking') ||
        lowerTitle.contains('براہ راست') ||
        lowerTitle.contains('direct booking')) {
      final match = RegExp(r'\((SB-[^\)]+)\)').firstMatch(rawTitle);
      final numStr = match != null ? ' (${match.group(1)})' : '';
      return (
        titleEn: 'New Direct Booking$numStr',
        titleUr: 'نئی براہ راست بکنگ$numStr',
        bodyEn: 'Customer has sent you a direct booking request.',
        bodyUr: 'گاہک نے آپ کو براہ راست بکنگ کی درخواست بھیجی ہے۔',
      );
    }

    if (lowerType.contains('payment') ||
        lowerType.contains('release') ||
        lowerTitle.contains('ادائیگی') ||
        lowerTitle.contains('payment')) {
      final match = RegExp(r'\((SB-[^\)]+)\)').firstMatch(rawTitle);
      final numStr = match != null ? ' (${match.group(1)})' : '';
      return (
        titleEn: 'Payment Received$numStr',
        titleUr: 'ادائیگی موصول ہو گئی$numStr',
        bodyEn: 'Customer approved the work. Funds credited to your account.',
        bodyUr: 'کسٹمر نے کام منظور کر لیا ہے۔ رقم آپ کے اکاؤنٹ میں شامل ہو گئی۔',
      );
    }

    if (lowerType.contains('review') ||
        lowerType.contains('rating') ||
        lowerTitle.contains('ریٹنگ') ||
        lowerTitle.contains('review')) {
      return (
        titleEn: 'New Review & Rating Received',
        titleUr: 'نئی ریٹنگ موصول ہوئی',
        bodyEn: 'Customer has rated and reviewed your service.',
        bodyUr: 'کسٹمر نے آپ کے کام پر رائے اور ریٹنگ دی ہے۔',
      );
    }

    if (lowerType.contains('cancelled') ||
        lowerTitle.contains('منسوخ') ||
        lowerTitle.contains('cancelled')) {
      return (
        titleEn: 'Booking Cancelled',
        titleUr: 'بکنگ منسوخ ہو گئی',
        bodyEn: 'The customer has cancelled the booking.',
        bodyUr: 'کسٹمر نے بکنگ منسوخ کر دی ہے۔',
      );
    }

    if (lowerType.contains('status') ||
        lowerTitle.contains('مکمل') ||
        lowerTitle.contains('complete')) {
      return (
        titleEn: 'Work Completed',
        titleUr: 'کام مکمل ہو گیا',
        bodyEn: 'Work status has been updated.',
        bodyUr: 'کام کا سٹیٹس اپ ڈیٹ ہو گیا ہے۔',
      );
    }

    if (lowerType.contains('bidrejected') ||
        lowerTitle.contains('جاب کسی اور کو') ||
        lowerTitle.contains('another')) {
      return (
        titleEn: 'Job Awarded to Another Worker',
        titleUr: 'جاب کسی اور کو مل گئی',
        bodyEn: 'Another bid was selected for this job.',
        bodyUr: 'اس کام پر دوسری بولی منتخب کر لی گئی ہے۔',
      );
    }

    if (lowerType.contains('reschedule') ||
        lowerTitle.contains('تبدیلی') ||
        lowerTitle.contains('reschedule')) {
      return (
        titleEn: 'Booking Reschedule Request',
        titleUr: 'وقت تبدیلی کی درخواست',
        bodyEn: 'Customer requested a schedule change.',
        bodyUr: 'کسٹمر نے وقت تبدیل کرنے کی درخواست کی ہے۔',
      );
    }

    final isUrduText = RegExp(r'[\u0600-\u06FF]').hasMatch(rawTitle);
    return (
      titleEn: isUrduText ? 'Notification' : rawTitle,
      titleUr: isUrduText ? rawTitle : 'نوٹیفکیشن',
      bodyEn: isUrduText ? 'You have a new notification update.' : rawBody,
      bodyUr: isUrduText ? rawBody : 'آپ کے پاس نیا نوٹیفکیشن ہے۔',
    );
  }

  @override
  List<WorkerNotificationModel> build() {
    final fbNotifsAsync = ref.watch(notificationsProvider);
    return fbNotifsAsync.maybeWhen(
      data: (fbNotifs) {
        return fbNotifs.map((n) {
          final lowerType = n.type.toLowerCase();
          IconData icon = Icons.notifications_active_outlined;
          Color iconColor = const Color(0xFF16365C);

          if (lowerType.contains('booking') || lowerType.contains('bid')) {
            icon = Icons.check_circle_rounded;
            iconColor = const Color(0xFF1E7A45);
          } else if (lowerType.contains('payment') ||
              lowerType.contains('wallet') ||
              lowerType.contains('release')) {
            icon = Icons.account_balance_wallet_rounded;
            iconColor = const Color(0xFF16365C);
          } else if (lowerType.contains('review') ||
              lowerType.contains('rating')) {
            icon = Icons.star_rounded;
            iconColor = const Color(0xFFE8803A);
          } else if (lowerType.contains('message') ||
              lowerType.contains('chat')) {
            icon = Icons.chat_bubble_rounded;
            iconColor = const Color(0xFF2563EB);
          } else if (lowerType.contains('dispute')) {
            icon = Icons.report_problem_rounded;
            iconColor = const Color(0xFFDC2626);
          } else if (lowerType.contains('job')) {
            icon = Icons.electric_bolt_rounded;
            iconColor = const Color(0xFFE8803A);
          }

          final localized = _resolveLocalizedTexts(
            type: n.type,
            rawTitle: n.title,
            rawBody: n.body,
          );

          return WorkerNotificationModel(
            id: n.id,
            type: n.type,
            refId: n.refId,
            title: localized.titleEn,
            urduTitle: localized.titleUr,
            message: localized.bodyEn,
            urduMessage: localized.bodyUr,
            time: _formatRelativeTime(n.createdAt?.toDate(), false),
            urduTime: _formatRelativeTime(n.createdAt?.toDate(), true),
            isUnread: !n.isRead,
            icon: icon,
            iconColor: iconColor,
          );
        }).toList();
      },
      orElse: () => const [],
    );
  }

  void markAllAsRead() {
    state = state
        .map((notification) => notification.copyWith(isUnread: false))
        .toList();
    ref.read(notificationViewModelProvider.notifier).markAllRead();
  }

  void markAsRead(String id) {
    state = state.map((notification) {
      if (notification.id == id) {
        return notification.copyWith(isUnread: false);
      }
      return notification;
    }).toList();
    if (id.isNotEmpty) {
      ref.read(notificationViewModelProvider.notifier).markRead(id);
    }
  }

  void removeNotification(String id) {
    state = state.where((notification) => notification.id != id).toList();
    if (id.isNotEmpty) {
      ref.read(notificationViewModelProvider.notifier).deleteNotification(id);
    }
  }
}

final workerNotificationProvider =
    NotifierProvider<WorkerNotificationNotifier, List<WorkerNotificationModel>>(
  WorkerNotificationNotifier.new,
);

// Worker Profile Provider

final workerProfileProviderA = Provider<WorkerProfileModelW>((ref) {
  return const WorkerProfileModelW(
    name: '',
    profession: '',
    location: '',
    rating: '0.0',
    completedJobs: '0 Jobs',
    experience: '0 Years',
    about: '',
    skills: [],
  );
});

// Worker avalibility provider

class WorkerAvailabilityNotifier extends Notifier<WorkerAvailabilityModel> {
  @override
  WorkerAvailabilityModel build() {
    final worker = ref.watch(currentWorkerProfileProvider).value;
    if (worker?.availability != null) {
      final data = worker!.availability!;
      return WorkerAvailabilityModel(
        isOnline: data['isOnline'] as bool? ?? true,
        isEmergencyJobs: data['emergencyJobs'] as bool? ?? false,
        radius: (data['serviceRadiusKm'] as num?)?.toDouble() ?? 5.0,
        startTime: data['startTime'] as String? ?? '9:00 AM',
        endTime: data['endTime'] as String? ?? '6:00 PM',
        selectedDays: (data['days'] is List)
            ? Set<String>.from((data['days'] as List).map((e) => e.toString()))
            : const {'Mon', 'Tue', 'Wed', 'Thu', 'Fri'},
      );
    }
    return const WorkerAvailabilityModel(
      isOnline: true,
      isEmergencyJobs: false,
      radius: 5,
      startTime: '9:00 AM',
      endTime: '6:00 PM',
      selectedDays: {'Mon', 'Tue', 'Wed', 'Thu', 'Fri'},
    );
  }

  void toggleOnline() {
    state = state.copyWith(isOnline: !state.isOnline);
  }

  void toggleEmergencyJobs() {
    state = state.copyWith(isEmergencyJobs: !state.isEmergencyJobs);
  }

  void updateRadius(double value) {
    state = state.copyWith(radius: value);
  }

  void toggleDay(String day) {
    final days = Set<String>.from(state.selectedDays);

    if (days.contains(day)) {
      days.remove(day);
    } else {
      days.add(day);
    }

    state = state.copyWith(selectedDays: days);
  }

  void updateStartTime(String value) {
    state = state.copyWith(startTime: value);
  }

  void updateEndTime(String value) {
    state = state.copyWith(endTime: value);
  }

  void setFromMap(Map<String, dynamic> data) {
    state = state.copyWith(
      isOnline: data['isOnline'] as bool? ?? state.isOnline,
      isEmergencyJobs: data['emergencyJobs'] as bool? ?? state.isEmergencyJobs,
      radius: (data['serviceRadiusKm'] as num?)?.toDouble() ?? state.radius,
      startTime: data['startTime'] as String? ?? state.startTime,
      endTime: data['endTime'] as String? ?? state.endTime,
      selectedDays: (data['days'] is List)
          ? Set<String>.from((data['days'] as List).map((e) => e.toString()))
          : state.selectedDays,
    );
  }
}

final workerAvailabilityProvider =
    NotifierProvider<WorkerAvailabilityNotifier, WorkerAvailabilityModel>(
  WorkerAvailabilityNotifier.new,
);

// Worker details Provider

final workerJobDetailsProvider = Provider<WorkerJobDetailsModel>((ref) {
  return const WorkerJobDetailsModel(
    id: '',
    title: '',
    urduTitle: '',
    postedTime: '',
    urduPostedTime: '',
    clientName: '',
    location: '',
    urduLocation: '',
    budget: '',
    urduBudget: '',
    timeFrame: '',
    urduTimeFrame: '',
    description: '',
    urduDescription: '',
    isUrgent: false,
    skills: [],
    urduSkills: [],
  );
});

// Active Jobs Provider

final workerActiveJobsProvider = Provider<List<WorkerActiveJobModel>>((ref) {
  final workerBookingsAsync = ref.watch(workerBookingsProvider);
  return workerBookingsAsync.maybeWhen(
    data: (bookings) {
      final activeBookings = bookings.where((b) =>
          b.status == BookingStatus.confirmed ||
          b.status == BookingStatus.inProgress).toList();
      return activeBookings.map((b) {
        final isInProgress = b.status == BookingStatus.inProgress;
        return WorkerActiveJobModel(
          id: b.id,
          clientName: b.clientName ?? 'Customer',
          serviceTitle: b.service.isNotEmpty ? b.service : 'General Service',
          urduServiceTitle: b.service.isNotEmpty ? b.service : 'عام سروس',
          location: b.address,
          urduLocation: b.address,
          scheduledTime: '${b.date}, ${b.time}',
          urduScheduledTime: '${b.date}, ${b.time}',
          price: 'Rs ${b.amount > 0 ? b.amount.toInt() : 0}',
          urduPrice: '${b.amount > 0 ? b.amount.toInt() : 0} روپے',
          status: isInProgress ? 'In Progress' : 'Scheduled',
          urduStatus: isInProgress ? 'جاری ہے' : 'طے شدہ',
          isInProgress: isInProgress,
        );
      }).toList();
    },
    orElse: () => const [],
  );
});

// Worker Chat List Provider

class WorkerChatDetailNotifier extends Notifier<List<WorkerChatMessageModel>> {
  @override
  List<WorkerChatMessageModel> build() {
    return const [];
  }

  void sendMessage(String message) {
    final text = message.trim();

    if (text.isEmpty) return;

    state = [
      ...state,
      WorkerChatMessageModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        time: 'Now',
        isMe: true,
      ),
    ];
  }
}

final workerChatDetailProvider =
    NotifierProvider<WorkerChatDetailNotifier, List<WorkerChatMessageModel>>(
  WorkerChatDetailNotifier.new,
);
