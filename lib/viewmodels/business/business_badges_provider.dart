import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/notification_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

/// One shared notifications listener for the Business user (limit 20).
final businessNotificationsStreamProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) {
    return Stream.value(const <NotificationModel>[]);
  }

  return FirebaseFirestore.instance
      .collection('notifications')
      .doc(user.uid)
      .collection('items')
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots()
      .map((snap) => snap.docs.map(NotificationModel.fromFirestore).toList());
});

/// Jobs tab badge = unread notifications of type newApplication
final businessJobsBadgeProvider = Provider.autoDispose<int>((ref) {
  final notifs = ref.watch(businessNotificationsStreamProvider).value ?? [];
  return notifs.where((n) => !n.isRead && n.type == 'newApplication').length;
});

/// Dashboard bell badge = all other unread notifications
final businessBellBadgeProvider = Provider.autoDispose<int>((ref) {
  final notifs = ref.watch(businessNotificationsStreamProvider).value ?? [];
  return notifs.where((n) => !n.isRead && n.type != 'newApplication').length;
});
