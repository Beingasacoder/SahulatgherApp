import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String? senderRole;
  final String text;
  final String? imageUrl;
  final bool isRead;
  final Timestamp? timestamp;

  const MessageModel({
    required this.id,
    required this.senderId,
    this.senderRole,
    required this.text,
    this.imageUrl,
    this.isRead = false,
    this.timestamp,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};

    Timestamp? parsedTimestamp;
    final rawTs = data['timestamp'] ?? data['createdAt'] ?? data['time'];
    if (rawTs is Timestamp) {
      parsedTimestamp = rawTs;
    } else if (rawTs is String) {
      final dt = DateTime.tryParse(rawTs);
      if (dt != null) parsedTimestamp = Timestamp.fromDate(dt);
    } else if (rawTs is int) {
      parsedTimestamp = Timestamp.fromMillisecondsSinceEpoch(rawTs);
    }

    return MessageModel(
      id: doc.id,
      senderId: data['senderId']?.toString() ?? '',
      senderRole: data['senderRole']?.toString(),
      text: (data['text'] ?? data['message'])?.toString() ?? '',
      imageUrl: data['imageUrl']?.toString(),
      isRead: data['isRead'] == true || data['isRead'] == 1,
      timestamp: parsedTimestamp,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'senderId': senderId,
        if (senderRole != null && senderRole!.isNotEmpty)
          'senderRole': senderRole,
        'text': text,
        if (imageUrl != null && imageUrl!.isNotEmpty) 'imageUrl': imageUrl,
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
  final Map<String, String>? participantNames;
  final Map<String, String>? participantRoles;
  final String? jobTitle;
  final Map<String, int>? unreadCounts;

  const ChatRoomModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.lastMessageTime,
    this.bookingId,
    this.participantNames,
    this.participantRoles,
    this.jobTitle,
    this.unreadCounts,
  });

  factory ChatRoomModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ChatRoomModel(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'],
      lastMessageTime: data['lastMessageTime'] as Timestamp?,
      bookingId: data['bookingId'],
      participantNames: data['participantNames'] != null
          ? Map<String, String>.from(data['participantNames'])
          : null,
      participantRoles: data['participantRoles'] != null
          ? Map<String, String>.from(data['participantRoles'])
          : null,
      jobTitle: data['jobTitle'],
      unreadCounts: data['unreadCounts'] != null
          ? Map<String, int>.from(
              (data['unreadCounts'] as Map).map(
                (k, v) => MapEntry(k.toString(), (v as num).toInt()),
              ),
            )
          : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'participants': participants,
        if (lastMessage != null) 'lastMessage': lastMessage,
        if (lastMessageTime != null) 'lastMessageTime': lastMessageTime,
        if (bookingId != null) 'bookingId': bookingId,
        if (participantNames != null) 'participantNames': participantNames,
        if (participantRoles != null) 'participantRoles': participantRoles,
        if (jobTitle != null) 'jobTitle': jobTitle,
        if (unreadCounts != null) 'unreadCounts': unreadCounts,
      };
}
