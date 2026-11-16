class WorkerChatMessageModel {
  final String id;
  final String text;
  final String? urduText;
  final String time;
  final String? urduTime;
  final bool isMe;

  const WorkerChatMessageModel({
    required this.id,
    required this.text,
    this.urduText,
    required this.time,
    this.urduTime,
    required this.isMe,
  });

  String localizedText(bool isUrdu) =>
      isUrdu && urduText != null ? urduText! : text;

  String localizedTime(bool isUrdu) =>
      isUrdu && urduTime != null ? urduTime! : time;
}
