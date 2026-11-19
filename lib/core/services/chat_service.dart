import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/message_model.dart';

class ChatService {
  final _db = FirebaseFirestore.instance;

  String _chatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return sorted.join('_');
  }

  Future<String> getOrCreateChatRoom(String myId, String otherId,
      {String? bookingId}) async {
    final chatId = _chatId(myId, otherId);
    final doc = _db.collection('chats').doc(chatId);
    final snap = await doc.get();
    if (!snap.exists) {
      await doc.set(ChatRoomModel(
        id: chatId,
        participants: [myId, otherId],
        bookingId: bookingId,
      ).toFirestore());
    }
    return chatId;
  }

  Future<void> sendMessage(String chatId, MessageModel message) async {
    final batch = _db.batch();
    final msgRef = _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc();
    batch.set(msgRef, message.toFirestore());
    batch.update(_db.collection('chats').doc(chatId), {
      'lastMessage': message.text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Stream<List<MessageModel>> messages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(MessageModel.fromFirestore).toList());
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
