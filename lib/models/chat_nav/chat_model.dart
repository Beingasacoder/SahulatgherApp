enum MessageKind { received, sent, system }

class ChatMessageModel {
  final String text;
  final String? urduText;
  final String time;
  final String? urduTime;
  final MessageKind kind;

  const ChatMessageModel({
    required this.text,
    this.urduText,
    required this.time,
    this.urduTime,
    required this.kind,
  });

  String localizedText(bool isUrdu) =>
      isUrdu && urduText != null ? urduText! : text;

  String localizedTime(bool isUrdu) =>
      isUrdu && urduTime != null ? urduTime! : time;
}

const List<ChatMessageModel> demoMessages = [
  ChatMessageModel(
    text: 'Assalam o alaikum, kya aap plumbing ka kaam kar sakte hain?',
    urduText: 'السلام علیکم، کیا آپ پلمبنگ کا کام کر سکتے ہیں؟',
    time: '2:15 PM',
    urduTime: '2:15 دوپہر',
    kind: MessageKind.received,
  ),
  ChatMessageModel(
    text: 'Ji, main expert plumber hoon. Kya masla hai?',
    urduText: 'جی، میں ماہر پلمبر ہوں۔ کیا مسئلہ ہے؟',
    time: '2:17 PM',
    urduTime: '2:17 دوپہر',
    kind: MessageKind.sent,
  ),
  ChatMessageModel(
    text: 'Kitchen sink band hai, pani nahi ja raha.',
    urduText: 'باورچی خانے کا سنک بند ہے، پانی نہیں نکل رہا۔',
    time: '2:18 PM',
    urduTime: '2:18 دوپہر',
    kind: MessageKind.received,
  ),
  ChatMessageModel(
    text: 'Inspection Rs 500. Kal subah 10 baje.',
    urduText: 'معائنہ فیس 500 روپے۔ کل صبح 10 بجے۔',
    time: '2:20 PM',
    urduTime: '2:20 دوپہر',
    kind: MessageKind.sent,
  ),
  ChatMessageModel(
    text: 'Charges theek hain. Location bhej doon?',
    urduText: 'چارجز ٹھیک ہیں۔ کیا میں لوکیشن بھیج دوں؟',
    time: '2:21 PM',
    urduTime: '2:21 دوپہر',
    kind: MessageKind.received,
  ),
  ChatMessageModel(
    text: 'Ji, booking confirm karo app se.',
    urduText: 'جی، ایپ کے ذریعے بکنگ کنفرم کر لیں۔',
    time: '2:22 PM',
    urduTime: '2:22 دوپہر',
    kind: MessageKind.sent,
  ),
  ChatMessageModel(
    text: 'Booking #1247 confirmed',
    urduText: 'بکنگ نمبر 1247 کی تصدیق ہو گئی',
    time: '2:23 PM',
    urduTime: '2:23 دوپہر',
    kind: MessageKind.system,
  ),
];
