import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/notification_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
import 'package:sahulatgher/viewmodels/chat/chat_viewmodel.dart';

/// One shared notifications listener (limit 20) for the signed-in client.
final clientNotificationsStreamProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value(const []);
  return ref
      .read(notificationServiceProvider)
      .notifications(user.uid, limit: 20);
});

/// Bookings tab badge = unread notifications of types paymentDue and bookingStatus.
final bookingsBadgeCountProvider = Provider<int>((ref) {
  final list = ref.watch(clientNotificationsStreamProvider).value ?? const [];
  return list
      .where((n) =>
          !n.isRead &&
          (n.type == 'paymentDue' || n.type == 'bookingStatus'))
      .length;
});

/// Home bell badge = all other unread notifications.
final homeBellBadgeCountProvider = Provider<int>((ref) {
  final list = ref.watch(clientNotificationsStreamProvider).value ?? const [];
  return list
      .where((n) =>
          !n.isRead &&
          n.type != 'paymentDue' &&
          n.type != 'bookingStatus')
      .length;
});

/// Chat tab badge = sum of my unreadCount across active chat rooms.
final chatBadgeCountProvider = Provider<int>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return 0;
  final rooms = ref.watch(myChatRoomsProvider).value ?? const [];
  return rooms.fold<int>(
    0,
    (sum, room) => sum + (room.unreadCounts?[user.uid] ?? 0),
  );
});
