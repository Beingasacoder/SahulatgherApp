import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String? urduTitle;
  final String? urduBody;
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
    this.urduTitle,
    this.urduBody,
    required this.type,
    bool read = false,
    bool? isRead,
    String? refId,
    String? payload,
    this.fromUid,
    this.createdAt,
  }) : read = isRead ?? read,
       refId = refId ?? payload;

  static Timestamp? _parseTimestamp(dynamic raw) {
    if (raw is Timestamp) return raw;
    if (raw is DateTime) return Timestamp.fromDate(raw);
    if (raw is int) return Timestamp.fromMillisecondsSinceEpoch(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      final dt = DateTime.tryParse(raw.trim());
      if (dt != null) return Timestamp.fromDate(dt);
    }
    return null;
  }

  static bool _parseBool(dynamic raw) {
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    if (raw is String) return raw.trim().toLowerCase() == 'true';
    return false;
  }

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final hasRead = data.containsKey('read');
    final hasIsRead = data.containsKey('isRead');
    final isReadBool = hasRead
        ? _parseBool(data['read'])
        : (hasIsRead ? _parseBool(data['isRead']) : false);
    final parsedRefId = (data['refId'] ??
            data['payload'] ??
            data['jobId'] ??
            data['bookingId'])
        ?.toString()
        .trim();

    return NotificationModel(
      id: doc.id,
      title: (data['title'] ?? '').toString(),
      body: (data['body'] ?? data['message'] ?? '').toString(),
      urduTitle: data['urduTitle']?.toString(),
      urduBody: (data['urduBody'] ?? data['urduMessage'])?.toString(),
      type: (data['type'] ?? 'general').toString(),
      read: isReadBool,
      refId: (parsedRefId != null && parsedRefId.isNotEmpty) ? parsedRefId : null,
      fromUid: data['fromUid']?.toString(),
      createdAt: _parseTimestamp(
        data['createdAt'] ?? data['timestamp'] ?? data['sentAt'] ?? data['updatedAt'],
      ),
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
