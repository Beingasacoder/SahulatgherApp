import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/notification_model.dart';

class NotificationService {
  final _db = FirebaseFirestore.instance;

  CollectionReference _notifCol(String uid) =>
      _db.collection('notifications').doc(uid).collection('items');

  Future<void> sendNotification({
    required String uid,
    required String title,
    required String body,
    required String type,
    String? payload,
  }) async {
    await _notifCol(uid).add(NotificationModel(
      id: '',
      title: title,
      body: body,
      type: type,
      payload: payload,
    ).toFirestore());
  }

  Stream<List<NotificationModel>> notifications(String uid) {
    return _notifCol(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(NotificationModel.fromFirestore).toList());
  }

  Future<void> markRead(String uid, String notifId) async {
    await _notifCol(uid).doc(notifId).update({'isRead': true});
  }

  Future<void> markAllRead(String uid) async {
    final batch = _db.batch();
    final snap =
        await _notifCol(uid).where('isRead', isEqualTo: false).get();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
