import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/model/chat_nav_model.dart/chat_model.dart';
import 'package:sahulatgher/model/chat_nav_model.dart/home_chat.dart';

final chatProvider = Provider<List<ChatModel>>((ref) {
  return demoChats;
});

// chat provider

final chatMessageProvider =
    NotifierProvider<ChatMessageNotifier, List<ChatMessageModel>>(
      ChatMessageNotifier.new,
    );

class ChatMessageNotifier extends Notifier<List<ChatMessageModel>> {
  @override
  List<ChatMessageModel> build() {
    return demoMessages;
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';

    final message = ChatMessageModel(
      text: text.trim(),
      time: '$hour:$minute $period',
      kind: MessageKind.sent,
    );

    state = [...state, message];
  }
}
