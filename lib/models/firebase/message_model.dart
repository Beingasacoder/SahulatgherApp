import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String text;
  final bool isRead;
  final Timestamp? timestamp;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.text,
    this.isRead = false,
    this.timestamp,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      isRead: data['isRead'] ?? false,
      timestamp: data['timestamp'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'senderId': senderId,
    'text': text,
    'isRead': isRead,
    'timestamp': FieldValue.serverTimestamp(),
  };
}

class ChatRoomModel {
  final String id;
  final List<String> participants;
  final String? lastMessage;
  final Timestamp? lastMessageTime;
  final String? bookingId;

  const ChatRoomModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.lastMessageTime,
    this.bookingId,
  });

  factory ChatRoomModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatRoomModel(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'],
      lastMessageTime: data['lastMessageTime'] as Timestamp?,
      bookingId: data['bookingId'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'participants': participants,
    if (lastMessage != null) 'lastMessage': lastMessage,
    if (lastMessageTime != null) 'lastMessageTime': lastMessageTime,
    if (bookingId != null) 'bookingId': bookingId,
  };
}
