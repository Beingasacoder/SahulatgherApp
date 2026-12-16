import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/notification_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';

// All notifications stream
final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value([]);
  return ref.read(notificationServiceProvider).notifications(user.uid);
});

// Unread count
final unreadNotifCountProvider = Provider<int>((ref) {
  final notifs = ref.watch(notificationsProvider).value ?? [];
  return notifs.where((n) => !n.isRead).length;
});

class NotificationViewModel extends Notifier<void> {
  @override
  void build() {}

  Future<void> markRead(String notifId) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;
    await ref.read(notificationServiceProvider).markRead(user.uid, notifId);
  }

  Future<void> markAllRead() async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;
    await ref.read(notificationServiceProvider).markAllRead(user.uid);
  }

  Future<void> deleteNotification(String notifId) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;
    await ref
        .read(notificationServiceProvider)
        .deleteNotification(user.uid, notifId);
  }
}

final notificationViewModelProvider =
    NotifierProvider<NotificationViewModel, void>(NotificationViewModel.new);
