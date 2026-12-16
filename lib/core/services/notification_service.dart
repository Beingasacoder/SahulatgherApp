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

  Stream<List<NotificationModel>> notifications(String uid, {int limit = 20}) {
    final fetchLimit = limit > 50 ? limit : 50;
    return _notifCol(uid).limit(fetchLimit).snapshots().map((snap) {
      final list = snap.docs.map(NotificationModel.fromFirestore).toList();
      list.sort((a, b) {
        final aMs = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bMs = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bMs.compareTo(aMs);
      });
      return list.length > limit ? list.sublist(0, limit) : list;
    });
  }

  Future<void> markRead(String uid, String notifId) async {
    await _notifCol(uid).doc(notifId).update({
      'read': true,
      'isRead': true,
    });
  }

  Future<void> markAllRead(String uid) async {
    final batch = _db.batch();
    final snap = await _notifCol(uid).get();
    var hasUpdates = false;
    for (final doc in snap.docs) {
      final model = NotificationModel.fromFirestore(doc);
      if (!model.isRead) {
        batch.update(doc.reference, {'read': true, 'isRead': true});
        hasUpdates = true;
      }
    }
    if (hasUpdates) {
      await batch.commit();
    }
  }

  Future<void> deleteNotification(String uid, String notifId) async {
    if (uid.isEmpty || notifId.isEmpty) return;
    await _notifCol(uid).doc(notifId).delete();
  }
}
