import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool read;
  final String? refId; // bookingId, jobId, payoutId, chatId, etc.
  final String? fromUid;
  final Timestamp? createdAt;

  // Backwards-compatibility getters
  bool get isRead => read;
  String? get payload => refId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    bool read = false,
    bool? isRead,
    String? refId,
    String? payload,
    this.fromUid,
    this.createdAt,
  }) : read = isRead ?? read,
       refId = refId ?? payload;

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final isReadBool = (data['read'] as bool?) ?? (data['isRead'] as bool?) ?? false;
    final parsedRefId = (data['refId'] as String?) ?? (data['payload'] as String?);

    return NotificationModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      type: data['type'] as String? ?? 'general',
      read: isReadBool,
      refId: parsedRefId,
      fromUid: data['fromUid'] as String?,
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'body': body,
    'type': type,
    'read': read,
    'isRead': read, // dual write for backward compatibility
    if (refId != null) ...{
      'refId': refId,
      'payload': refId,
    },
    if (fromUid != null) 'fromUid': fromUid,
    'createdAt': createdAt ?? FieldValue.serverTimestamp(),
  };

  NotificationModel copyWith({
    bool? read,
    bool? isRead,
    String? refId,
    String? payload,
    String? fromUid,
  }) => NotificationModel(
    id: id,
    title: title,
    body: body,
    type: type,
    read: read ?? isRead ?? this.read,
    refId: refId ?? payload ?? this.refId,
    fromUid: fromUid ?? this.fromUid,
    createdAt: createdAt,
  );
}
