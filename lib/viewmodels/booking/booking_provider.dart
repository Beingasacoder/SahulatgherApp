import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/job_service.dart';
import 'package:sahulatgher/models/booking/my_booking_model.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';

final myBookingProvider = NotifierProvider<MyBookingNotifier, int>(
  MyBookingNotifier.new,
);

class MyBookingNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void changeTab(int index) {
    state = index;
  }
}

final _myClientJobsStreamProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.read(jobServiceProvider).clientJobs(user.uid);
});

final filteredBookingsProvider = Provider<List<MyBookingModel>>((ref) {
  final selectedTab = ref.watch(myBookingProvider);
  final clientBookings = ref.watch(clientBookingsProvider).value ?? const [];
  final clientJobs = ref.watch(_myClientJobsStreamProvider).value ?? const [];

  final List<MyBookingModel> jobItems = clientJobs.where((j) {
    final st = (j['status'] as String? ?? 'open').toLowerCase();
    return st == 'open' || st == 'pending';
  }).map((j) {
    final title = (j['title'] as String?) ?? 'Posted Job';
    final cat = (j['category'] as String?) ?? 'Service';
    final bidsCount = (j['bidsCount'] as num?)?.toInt() ?? 0;
    final location = (j['location'] ?? j['address'] ?? 'Lahore').toString();
    final rawTs = j['createdAt'];
    String dateStr = 'Recent';
    if (rawTs is Timestamp) {
      final dt = rawTs.toDate();
      dateStr = '${dt.day}/${dt.month}/${dt.year}';
    } else if (rawTs is DateTime) {
      dateStr = '${rawTs.day}/${rawTs.month}/${rawTs.year}';
    }
    final bidsText =
        bidsCount > 0 ? '$bidsCount Bids Received' : 'Waiting for Bids';

    return MyBookingModel(
      id: j['id'] as String?,
      isJob: true,
      rawStatus: (j['status'] as String?) ?? 'open',
      title: title,
      urduTitle: title,
      name: '$cat • $bidsText',
      initial: cat.isNotEmpty ? cat[0].toUpperCase() : 'J',
      date: dateStr,
      urduDate: dateStr,
      time: bidsCount > 0 ? '$bidsCount bids' : 'Open',
      location: location,
      urduLocation: location,
      status: bidsCount > 0 ? '$bidsCount Bids' : 'Open Job',
      urduStatus: bidsCount > 0 ? '$bidsCount بولیاں' : 'اوپن جاب',
    );
  }).toList();

  final List<MyBookingModel> bookingItems = clientBookings.map((b) {
    final raw = b.rawStatus;
    final isPending = raw == 'pending' || raw == 'requested';
    final isOngoing = raw == 'accepted' ||
        raw == 'confirmed' ||
        raw == 'onTheWay' ||
        raw == 'arrived' ||
        raw == 'inProgress' ||
        raw == 'completedByWorker' ||
        b.status == BookingStatus.inProgress ||
        b.status == BookingStatus.confirmed;
    final isCompleted =
        raw == 'approved' || raw == 'paid' || raw == 'completed';

    String statusStr;
    String urduStatusStr;
    switch (raw) {
      case 'requested':
        statusStr = 'Request Sent';
        urduStatusStr = 'درخواست بھیجی گئی';
        break;
      case 'pending':
        statusStr = 'Pending';
        urduStatusStr = 'زیر التواء';
        break;
      case 'accepted':
      case 'confirmed':
        statusStr = 'Worker Assigned';
        urduStatusStr = 'مستری مل گیا';
        break;
      case 'onTheWay':
        statusStr = 'On the Way';
        urduStatusStr = 'راستے میں';
        break;
      case 'arrived':
        statusStr = 'Arrived';
        urduStatusStr = 'پہنچ گئے';
        break;
      case 'inProgress':
        statusStr = 'In Progress';
        urduStatusStr = 'کام جاری ہے';
        break;
      case 'completedByWorker':
        statusStr = 'Work Done';
        urduStatusStr = 'کام مکمل';
        break;
      case 'approved':
        statusStr = 'Approved';
        urduStatusStr = 'منظور شدہ';
        break;
      case 'paid':
        statusStr = 'Paid';
        urduStatusStr = 'ادائیگی مکمل';
        break;
      case 'completed':
        statusStr = 'Completed';
        urduStatusStr = 'مکمل';
        break;
      case 'cancelled':
      case 'rejected':
        statusStr = 'Cancelled';
        urduStatusStr = 'منسوخ';
        break;
      default:
        statusStr = isPending
            ? 'Request Sent'
            : isOngoing
                ? 'In Progress'
                : isCompleted
                    ? 'Completed'
                    : 'Cancelled';
        urduStatusStr = isPending
            ? 'درخواست بھیجی گئی'
            : isOngoing
                ? 'کام جاری ہے'
                : isCompleted
                    ? 'مکمل'
                    : 'منسوخ';
    }

    final isUnassigned = raw == 'requested' || raw == 'pending';
    final workerName = (b.workerName != null &&
            b.workerName!.trim().isNotEmpty &&
            b.workerName!.trim().toLowerCase() != 'worker' &&
            b.workerName!.trim().toLowerCase() != 'sahulat worker')
        ? b.workerName!.trim()
        : (isUnassigned ? 'Worker Assigning...' : 'Sahulat Worker');
    final initials = workerName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase())
        .take(2)
        .join();

    return MyBookingModel(
      id: b.id,
      isJob: false,
      rawStatus: raw,
      title: b.service.isNotEmpty ? b.service : 'General Service',
      urduTitle: b.service.isNotEmpty ? b.service : 'عام سروس',
      name: workerName,
      initial: initials.isEmpty ? 'SW' : initials,
      date: b.date.isNotEmpty ? b.date : 'Today',
      urduDate: b.date.isNotEmpty ? b.date : 'آج',
      time: b.time.isNotEmpty ? b.time : 'Available',
      location: b.address.isNotEmpty ? b.address : 'Lahore',
      urduLocation: b.address.isNotEmpty ? b.address : 'لاہور',
      status: statusStr,
      urduStatus: urduStatusStr,
    );
  }).toList();

  final allItems = [...bookingItems, ...jobItems];

  if (selectedTab == 0) {
    return allItems.where((item) {
      if (item.isJob) return true;
      final raw = item.rawStatus.toLowerCase();
      return raw == 'pending' ||
          raw == 'requested' ||
          raw == 'accepted' ||
          raw == 'confirmed';
    }).toList();
  }

  if (selectedTab == 1) {
    return allItems.where((item) {
      if (item.isJob) return false;
      final raw = item.rawStatus;
      return raw == 'requested' ||
          raw == 'pending' ||
          raw == 'accepted' ||
          raw == 'confirmed' ||
          raw == 'onTheWay' ||
          raw == 'arrived' ||
          raw == 'inProgress' ||
          raw == 'completedByWorker';
    }).toList();
  }

  return allItems;
});
