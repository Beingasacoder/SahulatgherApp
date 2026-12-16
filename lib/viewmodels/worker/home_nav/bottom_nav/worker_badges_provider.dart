import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/notification_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_dashbord.dart';

/// Single notifications listener (limit 20), no extra Firestore reads.
final workerNotificationsStreamProvider =
    StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) {
    return Stream.value(const []);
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

/// My Bids tab badge = unread notifications of type bidAccepted or bidRejected
final workerMyBidsBadgeProvider = Provider<int>((ref) {
  final notifs = ref.watch(workerNotificationsStreamProvider).value ?? [];
  return notifs
      .where((n) =>
          !n.isRead && (n.type == 'bidAccepted' || n.type == 'bidRejected'))
      .length;
});

/// Home bell badge = other unread notifications
final workerHomeBellBadgeProvider = Provider<int>((ref) {
  final notifs = ref.watch(workerNotificationsStreamProvider).value ?? [];
  return notifs
      .where((n) =>
          !n.isRead && n.type != 'bidAccepted' && n.type != 'bidRejected')
      .length;
});

/// Chat tab badge = sum of my unreadCount over chats
final workerChatBadgeProvider = Provider<int>((ref) {
  final chats = ref.watch(workerChatListProvider);
  return chats.fold<int>(0, (total, chat) => total + chat.unreadCount);
});
