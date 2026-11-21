import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    return const WorkerBidsState(
      bids: [
        // 5 Pending Bids (matching Screenshot: Pending (5))
        WorkerBidModel(
          id: '1',
          jobId: 'job_101',
          jobTitle: 'Electrical Repair Needed',
          clientInitials: 'AK',
          clientName: 'Ahmed Khan',
          rating: 4.8,
          isVerified: true,
          status: WorkerBidStatus.newBid,
          amount: 'Rs 3,200',
          submittedTime: 'Submitted 2 hours ago',
          urduSubmittedTime: '2 گھنٹے پہلے جمع کروائی',
          note: '"DHA Phase 5 — available for immediate start"',
          urduNote: '"ڈی ایچ اے فیز 5 — فوری کام شروع کرنے کے لیے دستیاب"',
        ),
        WorkerBidModel(
          id: '2',
          jobId: 'job_102',
          jobTitle: 'Electrical Repair Needed',
          clientInitials: 'AK',
          clientName: 'Ahmed Khan',
          rating: 4.8,
          isVerified: true,
          status: WorkerBidStatus.newBid,
          amount: 'Rs 1,100',
          submittedTime: 'Submitted kal subah',
          urduSubmittedTime: 'کل صبح جمع کروائی',
          note: '"Gulshan area — can visit tomorrow for inspection"',
          urduNote: '"گلشن علاقہ — کل معائنے کے لیے وزٹ کر سکتا ہوں"',
        ),
        WorkerBidModel(
          id: '3',
          jobId: 'job_103',
          jobTitle: 'UPS Battery Installation',
          clientInitials: 'MR',
          clientName: 'Muhammad Rashid',
          rating: 4.9,
          isVerified: true,
          status: WorkerBidStatus.newBid,
          amount: 'Rs 2,500',
          submittedTime: 'Submitted 4 hours ago',
          urduSubmittedTime: '4 گھنٹے پہلے جمع کروائی',
          note: '"Model Town — tools and genuine parts available"',
          urduNote: '"ماڈل ٹاؤن — تمام ضروری اوزار اور اصل پرزے دستیاب ہیں"',
        ),
        WorkerBidModel(
          id: '4',
          jobId: 'job_104',
          jobTitle: 'Short Circuit & Breaker Fix',
          clientInitials: 'TA',
          clientName: 'Tariq Ali',
          rating: 4.7,
          isVerified: true,
          status: WorkerBidStatus.newBid,
          amount: 'Rs 4,000',
          submittedTime: 'Submitted yesterday',
          urduSubmittedTime: 'کل جمع کروائی',
          note: '"Johar Town — Complete short circuit repair & testing"',
          urduNote: '"جوہر ٹاؤن — مکمل شارٹ سرکٹ فالٹ ٹریسنگ اور تسلی بخش حل"',
        ),
        WorkerBidModel(
          id: '5',
          jobId: 'job_105',
          jobTitle: 'Ceiling Fan & Board Wiring',
          clientInitials: 'BS',
          clientName: 'Bilal Siddiqui',
          rating: 4.9,
          isVerified: true,
          status: WorkerBidStatus.newBid,
          amount: 'Rs 1,800',
          submittedTime: 'Submitted 2 days ago',
          urduSubmittedTime: '2 دن پہلے جمع کروائی',
          note: '"Cantt — Same day UPS installation and testing"',
          urduNote: '"کینٹ — اسی دن یو پی ایس انسٹالیشن اور مکمل ٹیسٹنگ"',
        ),

        // 2 Accepted Bids (matching Screenshot: Accepted (2))
        WorkerBidModel(
          id: '6',
          jobId: 'job_106',
          jobTitle: 'Commercial AC Wiring',
          clientInitials: 'AK',
          clientName: 'Ahmed Khan',
          rating: 4.8,
          isVerified: true,
          status: WorkerBidStatus.accepted,
          amount: 'Rs 8,500',
          submittedTime: 'Submitted 12 Oct',
          urduSubmittedTime: '12 اکتوبر کو جمع کروائی',
          note: '"Gulberg III — 5 years commercial AC experience"',
          urduNote: '"گلبرگ III — کمرشل اے سی وائرنگ کا 5 سالہ تصدیق شدہ تجربہ"',
        ),
        WorkerBidModel(
          id: '7',
          jobId: 'job_107',
          jobTitle: 'Main Distribution Box Upgrade',
          clientInitials: 'UK',
          clientName: 'Usman Khalid',
          rating: 5.0,
          isVerified: true,
          status: WorkerBidStatus.accepted,
          amount: 'Rs 6,200',
          submittedTime: 'Submitted 15 Oct',
          urduSubmittedTime: '15 اکتوبر کو جمع کروائی',
          note: '"Wapda Town — High voltage breaker fitting and safety test"',
          urduNote: '"واپڈا ٹاؤن — ہائی وولٹیج بریکر فٹنگ اور مکمل سیفٹی چیک"',
        ),

        // 1 Rejected Bid (matching Screenshot: Rejected (1))
        WorkerBidModel(
          id: '8',
          jobId: 'job_108',
          jobTitle: 'Generator Changeover Switch',
          clientInitials: 'HK',
          clientName: 'Hamza Karim',
          rating: 4.6,
          isVerified: true,
          status: WorkerBidStatus.rejected,
          amount: 'Rs 5,500',
          submittedTime: 'Submitted 18 Oct',
          urduSubmittedTime: '18 اکتوبر کو جمع کروائی',
          note: '"Faisal Town — Industrial generator maintenance"',
          urduNote: '"فیصل ٹاؤن — انڈسٹریل جنریٹر مینٹیننس"',
        ),
      ],
    );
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
}

final workerBidsProvider =
    NotifierProvider<WorkerBidsNotifier, WorkerBidsState>(
      WorkerBidsNotifier.new,
    );

// Notifecation provider

class WorkerNotificationNotifier
    extends Notifier<List<WorkerNotificationModel>> {
  @override
  List<WorkerNotificationModel> build() {
    return const [
      WorkerNotificationModel(
        id: '1',
        title: 'New Job Alert! ⚡',
        urduTitle: 'نیا کام دستیاب ہے! ⚡',
        message:
            'An electrician is needed in DHA Phase 5. Budget: Rs 2.5k - 4k.',
        urduMessage:
            'ڈی ایچ اے فیز 5 میں الیکٹریشن درکار ہے۔ بجٹ: 2,500 - 4,000 روپے',
        time: '10 min ago',
        urduTime: '10 منٹ پہلے',
        isUnread: true,
        icon: Icons.electric_bolt_rounded,
        iconColor: Color(0xFFE8803A),
      ),
      WorkerNotificationModel(
        id: '2',
        title: 'Bid Accepted! 🎉',
        urduTitle: 'بولی منظور ہو گئی! 🎉',
        message:
            'Ahmed Khan has accepted your Rs 3,200 bid. Check booking details.',
        urduMessage:
            'احمد خان نے آپ کی 3,200 روپے کی بولی قبول کر لی ہے۔ بکنگ تفصیلات دیکھیں۔',
        time: '1 hour ago',
        urduTime: '1 گھنٹہ پہلے',
        isUnread: true,
        icon: Icons.check_circle_rounded,
        iconColor: Color(0xFF1E7A45),
      ),
      WorkerNotificationModel(
        id: '3',
        title: 'Payment Received 💰',
        urduTitle: 'ادائیگی موصول ہوئی 💰',
        message: 'Rs 3,325 has been added to your wallet balance.',
        urduMessage: '3,325 روپے آپ کے والٹ بیلنس میں شامل کر دیے گئے ہیں۔',
        time: 'Yesterday',
        urduTime: 'کل',
        isUnread: false,
        icon: Icons.account_balance_wallet_rounded,
        iconColor: Color(0xFF16365C),
      ),
      WorkerNotificationModel(
        id: '4',
        title: 'Document Approved ✔️',
        urduTitle: 'دستاویز منظور ہو گئی ✔️',
        message: 'Your CNIC document has been successfully verified.',
        urduMessage: 'آپ کا قومی شناختی کارڈ کامیابی کے ساتھ تصدیق ہو چکا ہے۔',
        time: '2 days ago',
        urduTime: '2 دن پہلے',
        isUnread: false,
        icon: Icons.verified_user_rounded,
        iconColor: Color(0xFF1E7A45),
      ),
    ];
  }

  void markAllAsRead() {
    state = state
        .map((notification) => notification.copyWith(isUnread: false))
        .toList();
  }

  void markAsRead(String id) {
    state = state.map((notification) {
      if (notification.id == id) {
        return notification.copyWith(isUnread: false);
      }
      return notification;
    }).toList();
  }
}

final workerNotificationProvider =
    NotifierProvider<WorkerNotificationNotifier, List<WorkerNotificationModel>>(
      WorkerNotificationNotifier.new,
    );

// Worker Profile Provider

final workerProfileProviderA = Provider<WorkerProfileModelW>((ref) {
  return const WorkerProfileModelW(
    name: 'Muhammad Asif',
    profession: 'Professional Electrician',
    location: 'Lahore, Pakistan',
    rating: '4.9',
    completedJobs: '124 Jobs',
    experience: '5 Years',
    about:
        'I have been providing domestic and commercial electrical services in Lahore for the past 5 years. Quality work, customer satisfaction, and reasonable prices are my priorities.',
    skills: [
      'Home Wiring',
      'UPS Fixing',
      'AC Installation',
      'Ceiling Fan',
      'Breaker Repair',
    ],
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
    id: '1',
    title: 'Electrical Work — Wiring Issue',
    urduTitle: 'بجلی کا کام — وائرنگ کا مسئلہ',
    postedTime: '2 hours ago',
    urduPostedTime: '2 گھنٹے پہلے',
    clientName: 'Ahmed Khan',
    location: 'DHA Phase 5, Lahore',
    urduLocation: 'ڈی ایچ اے فیز 5، لاہور',
    budget: 'Rs 2.5k - 4k',
    urduBudget: '2,500 - 4,000 روپے',
    timeFrame: 'Same Day',
    urduTimeFrame: 'آج ہی',
    description:
        'Smoke is coming from the main switchboard of the house, '
        'and the lights in three rooms have stopped working. '
        'Urgent wiring inspection and repair are required. '
        'The client will provide the required materials.',
    urduDescription:
        'گھر کے مین سوئچ بورڈ سے دھواں نکل رہا ہے، اور تین کمروں کی لائٹس بند ہو چکی ہیں۔ '
        'فوری طور پر وائرنگ کا معائنہ اور مرمت درکار ہے۔ '
        'ضروری سامان کلائنٹ فراہم کرے گا۔',
    isUrgent: true,
    skills: ['Wiring', 'Switch Board', 'Safety'],
    urduSkills: ['وائرنگ', 'سوئچ بورڈ', 'حفاظتی اقدامات'],
  );
});

// Active Jobs Provider

final workerActiveJobsProvider = Provider<List<WorkerActiveJobModel>>((ref) {
  final workerBookingsAsync = ref.watch(workerBookingsProvider);
  return workerBookingsAsync.maybeWhen(
    data: (bookings) {
      if (bookings.isNotEmpty) {
        return bookings.map((b) {
          final isInProgress = b.status == BookingStatus.inProgress;
          return WorkerActiveJobModel(
            id: b.id,
            clientName: b.clientName ?? 'Customer',
            serviceTitle: b.service.isNotEmpty ? b.service : 'General Service',
            urduServiceTitle: b.service.isNotEmpty ? b.service : 'عام سروس',
            location: b.address.isNotEmpty ? b.address : 'Lahore',
            urduLocation: b.address.isNotEmpty ? b.address : 'لاہور',
            scheduledTime: '${b.date}, ${b.time}',
            urduScheduledTime: '${b.date}, ${b.time}',
            price: 'Rs ${b.amount > 0 ? b.amount.toInt() : 1500}',
            urduPrice: '${b.amount > 0 ? b.amount.toInt() : 1500} روپے',
            status: isInProgress ? 'In Progress' : 'Scheduled',
            urduStatus: isInProgress ? 'جاری ہے' : 'طے شدہ',
            isInProgress: isInProgress,
          );
        }).toList();
      }
      return const [
        WorkerActiveJobModel(
          id: '1',
          clientName: 'Ahmed Khan',
          serviceTitle: 'Electrician — Wiring Repair',
          urduServiceTitle: 'الیکٹریشن — وائرنگ کی مرمت',
          location: 'DHA Phase 5, Lahore',
          urduLocation: 'ڈی ایچ اے فیز 5، لاہور',
          scheduledTime: 'Today, 3:00 PM',
          urduScheduledTime: 'آج، سہ پہر 3:00',
          price: 'Rs 3,500',
          urduPrice: '3,500 روپے',
          status: 'In Progress',
          urduStatus: 'جاری ہے',
          isInProgress: true,
        ),
        WorkerActiveJobModel(
          id: '2',
          clientName: 'Farhan Ali',
          serviceTitle: 'Switch Board & Breaker Replacement',
          urduServiceTitle: 'سوئچ بورڈ اور بریکر کی تبدیلی',
          location: 'Gulberg III, Lahore',
          urduLocation: 'گلبرگ 3، لاہور',
          scheduledTime: 'Tomorrow, 11:00 AM',
          urduScheduledTime: 'کل، صبح 11:00',
          price: 'Rs 2,200',
          urduPrice: '2,200 روپے',
          status: 'Scheduled',
          urduStatus: 'طے شدہ',
          isInProgress: false,
        ),
      ];
    },
    orElse: () => const [
      WorkerActiveJobModel(
        id: '1',
        clientName: 'Ahmed Khan',
        serviceTitle: 'Electrician — Wiring Repair',
        urduServiceTitle: 'الیکٹریشن — وائرنگ کی مرمت',
        location: 'DHA Phase 5, Lahore',
        urduLocation: 'ڈی ایچ اے فیز 5، لاہور',
        scheduledTime: 'Today, 3:00 PM',
        urduScheduledTime: 'آج، سہ پہر 3:00',
        price: 'Rs 3,500',
        urduPrice: '3,500 روپے',
        status: 'In Progress',
        urduStatus: 'جاری ہے',
        isInProgress: true,
      ),
      WorkerActiveJobModel(
        id: '2',
        clientName: 'Farhan Ali',
        serviceTitle: 'Switch Board & Breaker Replacement',
        urduServiceTitle: 'سوئچ بورڈ اور بریکر کی تبدیلی',
        location: 'Gulberg III, Lahore',
        urduLocation: 'گلبرگ 3، لاہور',
        scheduledTime: 'Tomorrow, 11:00 AM',
        urduScheduledTime: 'کل، صبح 11:00',
        price: 'Rs 2,200',
        urduPrice: '2,200 روپے',
        status: 'Scheduled',
        urduStatus: 'طے شدہ',
        isInProgress: false,
      ),
    ],
  );
});

// Worker Chat List Provider





class WorkerChatDetailNotifier
    extends Notifier<List<WorkerChatMessageModel>> {
  @override
  List<WorkerChatMessageModel> build() {
    return const [
      WorkerChatMessageModel(
        id: '1',
        text: 'Assalam o alaikum, can you come tomorrow at 9 AM?',
        urduText: 'السلام علیکم، کیا آپ کل صبح 9 بجے آ سکتے ہیں؟',
        time: '2:15 PM',
        urduTime: '2:15 دوپہر',
        isMe: false,
      ),
      WorkerChatMessageModel(
        id: '2',
        text: 'Wa alaikum assalam! Yes, I will come tomorrow at 9 AM.',
        urduText: 'وعلیکم السلام! جی ہاں، میں کل صبح 9 بجے پہنچ جاؤں گا۔',
        time: '2:16 PM',
        urduTime: '2:16 دوپہر',
        isMe: true,
      ),
      WorkerChatMessageModel(
        id: '3',
        text: 'I am sharing the location, DHA Phase 5 Block D.',
        urduText: 'میں لوکیشن شیئر کر رہا ہوں، ڈی ایچ اے فیز 5 بلاک ڈی۔',
        time: '2:17 PM',
        urduTime: '2:17 دوپہر',
        isMe: false,
      ),
      WorkerChatMessageModel(
        id: '4',
        text: 'Alright, I will reach there 15 minutes early.',
        urduText: 'ٹھیک ہے، میں 15 منٹ پہلے پہنچ جاؤں گا۔',
        time: '2:18 PM',
        urduTime: '2:18 دوپہر',
        isMe: true,
      ),
      WorkerChatMessageModel(
        id: '5',
        text: 'Approximately how much will it cost?',
        urduText: 'اندازاً کتنا خرچ آئے گا؟',
        time: '2:19 PM',
        urduTime: '2:19 دوپہر',
        isMe: false,
      ),
      WorkerChatMessageModel(
        id: '6',
        text: 'I will confirm after inspection, but it will be between Rs 2,000 and 3,500.',
        urduText: 'معائنے کے بعد حتمی بتاؤں گا، لیکن 2,000 سے 3,500 روپے کے درمیان ہو گا۔',
        time: '2:20 PM',
        urduTime: '2:20 دوپہر',
        isMe: true,
      ),
      WorkerChatMessageModel(
        id: '7',
        text: 'Alright, see you tomorrow.',
        urduText: 'ٹھیک ہے، کل ملتے ہیں۔',
        time: '2:22 PM',
        urduTime: '2:22 دوپہر',
        isMe: false,
      ),
    ];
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

final workerChatDetailProvider = NotifierProvider<
    WorkerChatDetailNotifier,
    List<WorkerChatMessageModel>>(
  WorkerChatDetailNotifier.new,
);
