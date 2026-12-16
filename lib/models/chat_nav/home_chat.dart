class ChatModel {
  final String name;
  final String lastMessage;
  final String time;
  final bool isUnread;
  final String? photoUrl;

  const ChatModel({
    required this.name,
    required this.lastMessage,
    required this.time,
    this.isUnread = false,
    this.photoUrl,
  });

  String get initials {
    final clean = name.split('(').first.trim();

    final parts = clean.split(RegExp(r'\s+')).where((part) => part.isNotEmpty);

    final letters = parts.take(2).map((part) => part[0].toUpperCase()).join();

    return letters.isEmpty ? '?' : letters;
  }
}

const List<ChatModel> demoChats = [
  ChatModel(
    name: 'Asif Ali (Plumber)',
    lastMessage: 'Bhai jaan, kal subha 10 baje aaunga.',
    time: '2m ago',
    isUnread: true,
  ),
  ChatModel(
    name: 'M. Bilal (Electrician)',
    lastMessage: 'Kaam ho gaya hai, payment bhejdein.',
    time: '1h ago',
  ),
  ChatModel(
    name: 'Zahid Khan (Painter)',
    lastMessage: 'Shukriya madam, feedback de dein.',
    time: 'Yesterday',
  ),
  ChatModel(
    name: 'Sajid Mahmood (Carpenter)',
    lastMessage: 'Aapka sofa tayaar hai.',
    time: '2 days ago',
  ),
];
