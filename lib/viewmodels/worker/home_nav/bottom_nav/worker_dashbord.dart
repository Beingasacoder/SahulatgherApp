import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/chat/worker_chat_list.dart';
import 'package:sahulatgher/models/worker/onboarding/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class WorkerDashboardNotifier extends Notifier<bool> {
  @override
  bool build() {
    final worker = ref.watch(currentWorkerProfileProvider).value;
    if (worker != null) {
      if (worker.availability != null) {
        if (worker.availability!['online'] is bool) {
          return worker.availability!['online'] as bool;
        }
        if (worker.availability!['isOnline'] is bool) {
          return worker.availability!['isOnline'] as bool;
        }
      }
      return worker.isAvailable;
    }
    return true;
  }

  /// Optimistic update with rollback on error
  Future<void> toggleOnline(bool value) async {
    final previousState = state;
    state = value;
    try {
      final user = ref.read(firebaseUserProvider).value ??
          ref.read(authServiceProvider).currentUser;
      if (user != null) {
        await ref.read(workerServiceProvider).toggleOnlineStatus(user.uid, value);
      }
    } catch (e) {
      state = previousState; // Rollback on error
      rethrow;
    }
  }
}

final workerOnlineProvider = NotifierProvider<WorkerDashboardNotifier, bool>(
  WorkerDashboardNotifier.new,
);

final workerDashboardProvider = Provider<WorkerDashboardModel>((ref) {
  return const WorkerDashboardModel(
    greeting: 'Good morning,',
    workerName: 'Muhammad Asif',
    totalEarnings: 'Rs 4,500',
    completedJobs: '3',
    rating: '4.9',
  );
});

final workerDashboardJobsProvider = Provider<List<WorkerDashboardJob>>((ref) {
  return const [
    WorkerDashboardJob(
      id: '1',
      title: 'UPS Battery aur Wiring ki Tabdeeli',
      category: 'ELECTRICIAN',
      location: 'Gulberg III, Lahore (Aap se 1.2 km door)',
      estimatedBudget: 'Rs 1,200 Budget',
      timeFrame: '5 mins ago',
      description:
          'UPS battery backup is not working properly. Wiring and load connections need to be checked.',
      postedTime: '5 mins ago',
      status: 'Open',
      isUrgent: false,
    ),
    WorkerDashboardJob(
      id: '2',
      title: 'Electrical Repair Needed',
      category: 'ELECTRICIAN',
      location: 'DHA Phase 5, Lahore',
      estimatedBudget: 'Rs 3,500',
      timeFrame: 'Same Day',
      description:
          'Smoke is coming from the main switchboard and lights in three rooms are not working. Urgent wiring inspection and repair required.',
      postedTime: 'Posted 2h ago',
      status: 'Open',
      isUrgent: true,
    ),
    WorkerDashboardJob(
      id: '3',
      title: 'Electrical Repair Needed',
      category: 'ELECTRICIAN',
      location: 'Gulshan, Karachi',
      estimatedBudget: 'Rs 1,200',
      timeFrame: 'Today',
      description:
          'Breaker trip issue and switch board wiring repair needed.',
      postedTime: 'Posted 5h ago',
      status: 'Open',
      isUrgent: false,
    ),
  ];
});

// worker chat details provider

class WorkerChatListNotifier extends Notifier<List<WorkerChatListModel>> {
  @override
  List<WorkerChatListModel> build() {
    return const [
      WorkerChatListModel(
        id: '1',
        name: 'Ahmed Khan',
        time: '12:15 PM',
        urduTime: '12:15 دوپہر',
        message: 'Please check the wiring issue urgently.',
        urduMessage: 'براہ کرم وائرنگ کا مسئلہ فوری چیک کریں۔',
        unreadCount: 2,
        role: 'Client (DHA Phase 5)',
        urduRole: 'کلائنٹ (ڈی ایچ اے فیز 5)',
      ),
      WorkerChatListModel(
        id: '2',
        name: 'Sajid Khan',
        time: '11:30 AM',
        urduTime: '11:30 صبح',
        message: 'How much will the AC gas refill cost?',
        urduMessage: 'اے سی گیس ری فل کے کتنے پیسے ہوں گے؟',
        unreadCount: 1,
        role: 'Client (Gulberg)',
        urduRole: 'کلائنٹ (گلبرگ)',
      ),
      WorkerChatListModel(
        id: '3',
        name: 'Kashif Butt',
        time: 'Yesterday',
        urduTime: 'کل',
        message: 'You did an excellent wiring job. Thank you.',
        urduMessage: 'آپ نے وائرنگ کا بہترین کام کیا۔ شکریہ۔',
        unreadCount: 0,
        role: 'Client (Model Town)',
        urduRole: 'کلائنٹ (ماڈل ٹاؤن)',
      ),
      WorkerChatListModel(
        id: '4',
        name: 'Zainab Bibi',
        time: '2 days ago',
        urduTime: '2 دن پہلے',
        message: 'Please come tomorrow at 10 AM to check the switchboard.',
        urduMessage: 'براہ کرم کل صبح 10 بجے سوئچ بورڈ چیک کرنے آ جائیں۔',
        unreadCount: 0,
        role: 'Client (Johar Town)',
        urduRole: 'کلائنٹ (جوہر ٹاؤن)',
      ),
    ];
  }

  void markAsRead(String id) {
    state = [
      for (final chat in state)
        if (chat.id == id) chat.copyWith(unreadCount: 0) else chat,
    ];
  }
}

final workerChatListProvider =
    NotifierProvider<WorkerChatListNotifier, List<WorkerChatListModel>>(
  WorkerChatListNotifier.new,
);

final workerChatSearchProvider = StateProvider<String>((ref) => '');

final filteredWorkerChatsProvider = Provider<List<WorkerChatListModel>>((ref) {
  final chats = ref.watch(workerChatListProvider);
  final search = ref.watch(workerChatSearchProvider).trim().toLowerCase();

  if (search.isEmpty) return chats;

  return chats.where((chat) {
    return chat.name.toLowerCase().contains(search) ||
        chat.message.toLowerCase().contains(search) ||
        chat.role.toLowerCase().contains(search);
  }).toList();
});
