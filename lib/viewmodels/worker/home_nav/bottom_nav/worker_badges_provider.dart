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
    // Mock / offline fallback: 1 bid notification, 2 other notifications
    return Stream.value([
      NotificationModel(
        id: 'mock_notif_1',
        title: 'Bid Accepted!',
        body: 'Your bid for Electrical Repair has been accepted.',
        type: 'bidAccepted',
        isRead: false,
        payload: 'job_106',
        createdAt: Timestamp.now(),
      ),
      NotificationModel(
        id: 'mock_notif_2',
        title: 'New Job in DHA',
        body: 'A client posted an electrical repair job nearby.',
        type: 'newJobNearby',
        isRead: false,
        payload: 'job_101',
        createdAt: Timestamp.now(),
      ),
    ]);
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
