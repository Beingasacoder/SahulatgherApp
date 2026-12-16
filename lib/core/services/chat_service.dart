import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/message_model.dart';

class ChatService {
  final _db = FirebaseFirestore.instance;

  static bool isGenericName(String? name) {
    if (name == null) return true;
    final trimmed = name.trim().toLowerCase();
    return trimmed.isEmpty ||
        trimmed == 'client' ||
        trimmed == 'customer' ||
        trimmed == 'worker' ||
        trimmed == 'user' ||
        trimmed == 'sahulat worker' ||
        trimmed.startsWith('client (') ||
        trimmed.startsWith('customer (') ||
        trimmed.startsWith('worker (') ||
        trimmed.startsWith('user (') ||
        trimmed.startsWith('sahulat worker (');
  }

  Future<String?> resolvePersonName(String uid,
      {String? roleHint, String? bookingId}) async {
    if (uid.isEmpty) return null;
    final isWorkerHint = roleHint == 'worker';

    // 1. If worker hint, check workers collection first
    if (isWorkerHint) {
      try {
        final wDoc = await _db.collection('workers').doc(uid).get();
        if (wDoc.exists) {
          final data = wDoc.data();
          final n = (data?['fullName'] ?? data?['name'] ?? data?['workerName'])
              ?.toString()
              .trim();
          if (n != null && n.isNotEmpty && !isGenericName(n)) return n;
        }
      } catch (_) {}
    }

    // 2. Check users collection
    try {
      final uDoc = await _db.collection('users').doc(uid).get();
      if (uDoc.exists) {
        final data = uDoc.data();
        final n = (data?['name'] ??
                data?['fullName'] ??
                data?['displayName'] ??
                data?['customerName'] ??
                data?['clientName'])
            ?.toString()
            .trim();
        if (n != null && n.isNotEmpty && !isGenericName(n)) return n;
      }
    } catch (_) {}

    // 3. Fallback to workers collection if not checked yet
    if (!isWorkerHint) {
      try {
        final wDoc = await _db.collection('workers').doc(uid).get();
        if (wDoc.exists) {
          final data = wDoc.data();
          final n = (data?['fullName'] ?? data?['name'] ?? data?['workerName'])
              ?.toString()
              .trim();
          if (n != null && n.isNotEmpty && !isGenericName(n)) return n;
        }
      } catch (_) {}
    }

    // 4. Check bookings by specific bookingId if provided
    if (bookingId != null && bookingId.isNotEmpty) {
      try {
        final bDoc = await _db.collection('bookings').doc(bookingId).get();
        if (bDoc.exists) {
          final data = bDoc.data();
          if (isWorkerHint) {
            final n = data?['workerName']?.toString().trim();
            if (n != null && n.isNotEmpty && !isGenericName(n)) return n;
          } else {
            final n = (data?['clientName'] ??
                    data?['customerName'] ??
                    data?['name'])
                ?.toString()
                .trim();
            if (n != null && n.isNotEmpty && !isGenericName(n)) return n;
          }
        }
      } catch (_) {}
    }

    // 5. Check bookings collection by workerId or clientId
    try {
      final query = isWorkerHint
          ? _db.collection('bookings').where('workerId', isEqualTo: uid).limit(3)
          : _db.collection('bookings').where('clientId', isEqualTo: uid).limit(3);
      final bSnap = await query.get();
      for (final doc in bSnap.docs) {
        final data = doc.data();
        final n = isWorkerHint
            ? data['workerName']?.toString().trim()
            : (data['clientName'] ?? data['customerName'] ?? data['name'])
                ?.toString()
                .trim();
        if (n != null && n.isNotEmpty && !isGenericName(n)) return n;
      }
    } catch (_) {}

    // 6. Check jobs collection
    try {
      if (!isWorkerHint) {
        final jSnap = await _db
            .collection('jobs')
            .where('postedBy', isEqualTo: uid)
            .limit(3)
            .get();
        for (final doc in jSnap.docs) {
          final data = doc.data();
          final n = (data['clientName'] ?? data['customerName'])?.toString().trim();
          if (n != null && n.isNotEmpty && !isGenericName(n)) return n;
        }
      } else {
        final jSnap = await _db
            .collection('jobs')
            .where('selectedWorkerId', isEqualTo: uid)
            .limit(3)
            .get();
        for (final doc in jSnap.docs) {
          final data = doc.data();
          final n = data['workerName']?.toString().trim();
          if (n != null && n.isNotEmpty && !isGenericName(n)) return n;
        }
      }
    } catch (_) {}

    return null;
  }

  String chatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return sorted.join('_');
  }

  Future<String> getOrCreateChatRoom(
    String myId,
    String otherId, {
    String? bookingId,
    String? myName,
    String? otherName,
    String? jobTitle,
    String? myRole,
    String? otherRole,
  }) async {
    final cId = chatId(myId, otherId);
    final doc = _db.collection('chats').doc(cId);
    DocumentSnapshot<Map<String, dynamic>>? snap;
    var docExists = false;
    try {
      snap = await doc.get();
      docExists = snap.exists;
    } on FirebaseException catch (e) {
      // Older rules with `resource.data.participants` throw permission-denied
      // when the chat document does not exist yet (resource == null).
      if (e.code != 'permission-denied') rethrow;
      docExists = false;
    }

    String resolvedOtherName = otherName?.trim() ?? '';
    if (isGenericName(resolvedOtherName)) {
      final fetched = await resolvePersonName(otherId, roleHint: otherRole);
      if (fetched != null && fetched.isNotEmpty) {
        resolvedOtherName = fetched;
      }
    }

    String resolvedMyName = myName?.trim() ?? '';
    if (isGenericName(resolvedMyName)) {
      final fetched = await resolvePersonName(myId, roleHint: myRole);
      if (fetched != null && fetched.isNotEmpty) {
        resolvedMyName = fetched;
      }
    }

    if (!docExists) {
      final names = <String, String>{};
      if (resolvedMyName.isNotEmpty) names[myId] = resolvedMyName;
      if (resolvedOtherName.isNotEmpty) names[otherId] = resolvedOtherName;

      final roles = <String, String>{};
      if (myRole != null && myRole.isNotEmpty) roles[myId] = myRole;
      if (otherRole != null && otherRole.isNotEmpty) roles[otherId] = otherRole;

      await doc.set(ChatRoomModel(
        id: cId,
        participants: [myId, otherId],
        bookingId: bookingId,
        participantNames: names.isNotEmpty ? names : null,
        participantRoles: roles.isNotEmpty ? roles : null,
        jobTitle: jobTitle,
        unreadCounts: {myId: 0, otherId: 0},
      ).toFirestore());
    } else {
      final updates = <String, dynamic>{};
      if (resolvedOtherName.isNotEmpty && !isGenericName(resolvedOtherName)) {
        updates['participantNames.$otherId'] = resolvedOtherName;
      }
      if (resolvedMyName.isNotEmpty && !isGenericName(resolvedMyName)) {
        updates['participantNames.$myId'] = resolvedMyName;
      }
      if (myRole != null && myRole.isNotEmpty) {
        updates['participantRoles.$myId'] = myRole;
      }
      if (otherRole != null && otherRole.isNotEmpty) {
        updates['participantRoles.$otherId'] = otherRole;
      }
      if (jobTitle != null && jobTitle.isNotEmpty) {
        updates['jobTitle'] = jobTitle;
      }
      if (bookingId != null && bookingId.isNotEmpty) {
        updates['bookingId'] = bookingId;
      }
      updates['participants'] = FieldValue.arrayUnion([myId, otherId]);
      if (updates.isNotEmpty) {
        await doc.update(updates);
      }
    }
    return cId;
  }

  Future<void> sendMessage(
    String targetChatId,
    MessageModel message, {
    String? receiverId,
  }) async {
    final batch = _db.batch();
    final msgRef = _db
        .collection('chats')
        .doc(targetChatId)
        .collection('messages')
        .doc();

    batch.set(msgRef, message.toFirestore());

    final Map<String, dynamic> updateData = {
      'lastMessage': message.text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    };

    if (receiverId != null && receiverId.isNotEmpty) {
      updateData['unreadCounts.$receiverId'] = FieldValue.increment(1);
    }

    batch.update(_db.collection('chats').doc(targetChatId), updateData);
    await batch.commit();
  }

  Future<void> markChatAsRead(String targetChatId, String myUid) async {
    try {
      final docRef = _db.collection('chats').doc(targetChatId);
      final doc = await docRef.get();
      if (!doc.exists) return;

      await docRef.update({
        'unreadCounts.$myUid': 0,
      });

      final unreadDocs = await docRef
          .collection('messages')
          .where('senderId', isNotEqualTo: myUid)
          .where('isRead', isEqualTo: false)
          .limit(20)
          .get();

      if (unreadDocs.docs.isNotEmpty) {
        final batch = _db.batch();
        for (final d in unreadDocs.docs) {
          batch.update(d.reference, {'isRead': true});
        }
        await batch.commit();
      }
    } catch (_) {}
  }

  Future<void> deleteMessage(String targetChatId, String messageId) async {
    try {
      if (targetChatId.isEmpty || messageId.isEmpty) return;
      final msgRef = _db
          .collection('chats')
          .doc(targetChatId)
          .collection('messages')
          .doc(messageId);
      await msgRef.delete();

      final latestSnap = await _db
          .collection('chats')
          .doc(targetChatId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (latestSnap.docs.isNotEmpty) {
        final lastData = latestSnap.docs.first.data();
        await _db.collection('chats').doc(targetChatId).update({
          'lastMessage': lastData['text'] ?? '',
          'lastMessageTime':
              lastData['timestamp'] ?? FieldValue.serverTimestamp(),
        });
      } else {
        await _db.collection('chats').doc(targetChatId).update({
          'lastMessage': '',
        });
      }
    } catch (_) {}
  }

  Future<void> deleteChatRoom(String targetChatId) async {
    try {
      if (targetChatId.isEmpty) return;
      final roomRef = _db.collection('chats').doc(targetChatId);

      // Delete all messages in the subcollection
      final messagesSnap = await roomRef.collection('messages').limit(400).get();
      if (messagesSnap.docs.isNotEmpty) {
        final batch = _db.batch();
        for (final doc in messagesSnap.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }

      // Delete the room document itself
      await roomRef.delete();
    } catch (_) {}
  }

  Stream<List<MessageModel>> messages(String targetChatId) {
    if (targetChatId.isEmpty) return Stream.value([]);
    return _db
        .collection('chats')
        .doc(targetChatId)
        .collection('messages')
        .snapshots()
        .map((snap) {
          final msgs = <MessageModel>[];
          for (final doc in snap.docs) {
            try {
              msgs.add(MessageModel.fromFirestore(doc));
            } catch (_) {}
          }
          msgs.sort((a, b) {
            final aTime = a.timestamp?.millisecondsSinceEpoch ?? 0;
            final bTime = b.timestamp?.millisecondsSinceEpoch ?? 0;
            return aTime.compareTo(bTime);
          });
          return msgs;
        });
  }

  Stream<List<ChatRoomModel>> myChats(String uid) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(ChatRoomModel.fromFirestore).toList();
          list.sort((a, b) {
            final aTime = a.lastMessageTime;
            final bTime = b.lastMessageTime;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
          return list;
        });
  }
}
