import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/chat_service.dart';
import 'package:sahulatgher/models/firebase/message_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final chatServiceProvider = Provider<ChatService>((ref) => ChatService());

// My chat rooms
final myChatRoomsProvider = StreamProvider<List<ChatRoomModel>>((ref) {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return Stream.value([]);
  return ref.read(chatServiceProvider).myChats(user.uid);
});

// Messages in a chat room
final chatMessagesProvider = StreamProvider.family<List<MessageModel>, String>((ref, chatId) {
  return ref.read(chatServiceProvider).messages(chatId);
});

class ChatState {
  final bool isLoading;
  final String? currentChatId;
  final String? errorMessage;

  const ChatState({this.isLoading = false, this.currentChatId, this.errorMessage});
  ChatState copyWith({bool? isLoading, String? currentChatId, String? errorMessage}) =>
    ChatState(isLoading: isLoading ?? this.isLoading, currentChatId: currentChatId ?? this.currentChatId, errorMessage: errorMessage);
}

class ChatViewModel extends Notifier<ChatState> {
  @override
  ChatState build() => const ChatState();

  Future<String?> openChat(String otherUserId, {String? bookingId}) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = ref.read(firebaseUserProvider).value;
      if (user == null) throw Exception('Not logged in');
      final chatId = await ref.read(chatServiceProvider).getOrCreateChatRoom(user.uid, otherUserId, bookingId: bookingId);
      state = state.copyWith(isLoading: false, currentChatId: chatId);
      return chatId;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> sendMessage(String chatId, String text) async {
    try {
      final user = ref.read(firebaseUserProvider).value;
      if (user == null) return;
      await ref.read(chatServiceProvider).sendMessage(chatId, MessageModel(id: '', senderId: user.uid, text: text));
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}

final chatViewModelProvider = NotifierProvider<ChatViewModel, ChatState>(ChatViewModel.new);
