class WorkerChatListModel {
  final String id;
  final String name;
  final String time;
  final String? urduTime;
  final String message;
  final String? urduMessage;
  final int unreadCount;
  final String role;
  final String? urduRole;
  final bool isOnline;

  const WorkerChatListModel({
    required this.id,
    required this.name,
    required this.time,
    this.urduTime,
    required this.message,
    this.urduMessage,
    required this.unreadCount,
    required this.role,
    this.urduRole,
    this.isOnline = true,
  });

  String localizedMessage(bool isUrdu) =>
      isUrdu && urduMessage != null ? urduMessage! : message;

  String localizedRole(bool isUrdu) =>
      isUrdu && urduRole != null ? urduRole! : role;

  String localizedTime(bool isUrdu) =>
      isUrdu && urduTime != null ? urduTime! : time;

  WorkerChatListModel copyWith({
    String? id,
    String? name,
    String? time,
    String? urduTime,
    String? message,
    String? urduMessage,
    int? unreadCount,
    String? role,
    String? urduRole,
    bool? isOnline,
  }) {
    return WorkerChatListModel(
      id: id ?? this.id,
      name: name ?? this.name,
      time: time ?? this.time,
      urduTime: urduTime ?? this.urduTime,
      message: message ?? this.message,
      urduMessage: urduMessage ?? this.urduMessage,
      unreadCount: unreadCount ?? this.unreadCount,
      role: role ?? this.role,
      urduRole: urduRole ?? this.urduRole,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}
