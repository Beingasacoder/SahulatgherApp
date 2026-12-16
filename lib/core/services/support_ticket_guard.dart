import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

bool _isApprovedVerification(Map<String, dynamic>? data) {
  if (data == null) return false;
  if (data['verification'] is Map) {
    final ver = data['verification'] as Map;
    return (ver['status'] ?? '').toString().toLowerCase() == 'approved';
  }
  return false;
}

bool _isExplicitlyDisabled(Map<String, dynamic>? data) {
  if (data == null) return false;
  if (data['verification'] is Map) {
    final ver = data['verification'] as Map;
    final verStatus = (ver['status'] ?? '').toString().toLowerCase();
    // Approved accounts can always create normal support tickets (ignore legacy supportTicketEnabled: false).
    if (verStatus == 'approved') return false;
    if (ver['supportTokenAllowed'] == false &&
        (verStatus == 'rejected' ||
            verStatus == 'suspended' ||
            verStatus == 'permanently_suspended')) {
      return true;
    }
  }
  if (data['supportTicketEnabled'] == false) return true;
  return false;
}

final _userProfileSnapshotProvider =
    StreamProvider.autoDispose.family<Map<String, dynamic>?, String>((ref, uid) {
  if (uid.isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.data());
});

final _workerProfileSnapshotProvider =
    StreamProvider.autoDispose.family<Map<String, dynamic>?, String>((ref, uid) {
  if (uid.isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('workers')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.data());
});

final _businessProfileSnapshotProvider =
    StreamProvider.autoDispose.family<Map<String, dynamic>?, String>((ref, uid) {
  if (uid.isEmpty) return Stream.value(null);
  return FirebaseFirestore.instance
      .collection('businesses')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.data());
});

/// Real-time stream checking per-user `users/{uid}.supportTicketEnabled`,
/// `workers/{uid}`, and `businesses/{uid}` (strictly per-user, no global switch).
final supportTicketAllowedProvider =
    StreamProvider.autoDispose.family<bool, String>((ref, uid) {
  final effectiveUid =
      uid.isNotEmpty ? uid : (FirebaseAuth.instance.currentUser?.uid ?? '');
  if (effectiveUid.isEmpty) return Stream.value(true);

  final userData =
      ref.watch(_userProfileSnapshotProvider(effectiveUid)).asData?.value;
  final workerData =
      ref.watch(_workerProfileSnapshotProvider(effectiveUid)).asData?.value;
  final businessData =
      ref.watch(_businessProfileSnapshotProvider(effectiveUid)).asData?.value;

  final userToggle = userData?['supportTicketEnabled'];
  if (userToggle is bool) {
    return Stream.value(userToggle);
  }

  final isApprovedAccount =
      _isApprovedVerification(workerData) || _isApprovedVerification(businessData);
  if (isApprovedAccount && userData?['status'] != 'blocked') {
    return Stream.value(true);
  }
  if (_isExplicitlyDisabled(workerData) || _isExplicitlyDisabled(businessData)) {
    return Stream.value(false);
  }
  return Stream.value(true);
});

/// Direct Firestore verification before creating a support ticket.
Future<bool> isSupportTicketGenerationAllowed(String uid) async {
  try {
    final db = FirebaseFirestore.instance;
    final effectiveUid =
        uid.isNotEmpty ? uid : (FirebaseAuth.instance.currentUser?.uid ?? '');
    if (effectiveUid.isEmpty) return false;

    Future<DocumentSnapshot<Map<String, dynamic>>> fetchFresh(
      DocumentReference<Map<String, dynamic>> docRef,
    ) async {
      try {
        return await docRef.get(const GetOptions(source: Source.server));
      } catch (_) {
        return await docRef.get();
      }
    }

    final results = await Future.wait([
      fetchFresh(db.collection('users').doc(effectiveUid)),
      fetchFresh(db.collection('workers').doc(effectiveUid)),
      fetchFresh(db.collection('businesses').doc(effectiveUid)),
    ]);

    final userData = results[0].data();
    final workerData = results[1].data();
    final businessData = results[2].data();

    final userToggle = userData?['supportTicketEnabled'];
    if (userToggle is bool) {
      debugPrint(
          '[SupportGuard] check uid=$effectiveUid userToggle=$userToggle');
      return userToggle;
    }

    final isApprovedAccount =
        _isApprovedVerification(workerData) || _isApprovedVerification(businessData);
    if (isApprovedAccount && userData?['status'] != 'blocked') {
      return true;
    }

    if (_isExplicitlyDisabled(workerData)) {
      debugPrint('[SupportGuard] check uid=$effectiveUid worker disabled');
      return false;
    }
    if (_isExplicitlyDisabled(businessData)) {
      debugPrint('[SupportGuard] check uid=$effectiveUid business disabled');
      return false;
    }

    return true;
  } catch (e) {
    debugPrint('[SupportGuard] check error=$e');
    return false;
  }
}

/// Returns true only when a support ticket is active (`open` or `replied`)
/// and has not been resolved, closed, or ended by suspension.
bool isActiveSupportTicket(Map<String, dynamic> data) {
  if (data['closedBySuspension'] == true || data['suspended'] == true) {
    return false;
  }
  if (data['resolvedAt'] != null || data['closedAt'] != null) {
    return false;
  }
  final status = (data['status'] ?? 'open').toString().trim().toLowerCase();
  return status == 'open' || status == 'replied';
}

/// Real-time Riverpod stream of active (`open` / `replied`) supportTickets for [uid],
/// sorted newest first. Resolved or closed tickets drop out immediately.
final activeSupportTicketsProvider = StreamProvider.autoDispose
    .family<List<QueryDocumentSnapshot<Map<String, dynamic>>>, String>(
        (ref, uid) {
  if (uid.isEmpty) return Stream.value(const []);
  return FirebaseFirestore.instance
      .collection('supportTickets')
      .where('uid', isEqualTo: uid)
      .snapshots()
      .map((snap) {
    final active =
        snap.docs.where((d) => isActiveSupportTicket(d.data())).toList();
    active.sort((a, b) {
      final aTs = a.data()['lastMessageAt'] ??
          a.data()['updatedAt'] ??
          a.data()['createdAt'];
      final bTs = b.data()['lastMessageAt'] ??
          b.data()['updatedAt'] ??
          b.data()['createdAt'];
      final aMs = aTs is Timestamp ? aTs.millisecondsSinceEpoch : 0;
      final bMs = bTs is Timestamp ? bTs.millisecondsSinceEpoch : 0;
      return bMs.compareTo(aMs);
    });
    return active;
  });
});
