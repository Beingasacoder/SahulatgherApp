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
    String? refId,
    String? fromUid,
  }) async {
    final targetRefId = refId ?? payload;
    await _notifCol(uid).add(NotificationModel(
      id: '',
      title: title,
      body: body,
      type: type,
      refId: targetRefId,
      fromUid: fromUid,
    ).toFirestore());
  }

  Stream<List<NotificationModel>> notifications(String uid) {
    return _notifCol(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(NotificationModel.fromFirestore).toList());
  }

  Future<void> markRead(String uid, String notifId) async {
    await _notifCol(uid).doc(notifId).update({
      'read': true,
      'isRead': true,
    });
  }

  Future<void> markAllRead(String uid) async {
    final batch = _db.batch();
    final snap =
        await _notifCol(uid).where('read', isEqualTo: false).get();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true, 'isRead': true});
    }
    await batch.commit();
  }
}
