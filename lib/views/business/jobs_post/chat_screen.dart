import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/chat_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/message_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/business_widgets/chat_widget.dart';

class _BusinessChatTickNotifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final _businessChatTickProvider =
    NotifierProvider.autoDispose<_BusinessChatTickNotifier, int>(
  _BusinessChatTickNotifier.new,
);

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  bool _initialized = false;
  bool _loadingRoom = true;
  bool _sending = false;
  bool _loadingOlder = false;
  bool _hasMoreOlder = false;

  String? _chatId;
  String? _otherUid;
  String _otherName = 'Worker';
  String _otherRole = '';
  String? _otherPhotoUrl;

  final List<MessageModel> _olderMessages = [];
  DocumentSnapshot? _oldestDoc;
  StreamSubscription<QuerySnapshot>? _messagesSub;
  StreamSubscription<DocumentSnapshot>? _userSub;
  List<MessageModel> _liveMessages = [];
  DateTime? _otherLastSeen;

  void _notifyUi() {
    if (!mounted) return;
    ref.read(_businessChatTickProvider.notifier).bump();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _initChat();
  }

  Future<void> _initChat() async {
    final myUid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (myUid.isEmpty) {
      _loadingRoom = false;
      _notifyUi();
      return;
    }

    final args = ModalRoute.of(context)?.settings.arguments;
    String? argChatId;
    String? argOtherUid;
    String? argName;
    String? argRole;
    String? argPhoto;

    if (args is Map<String, dynamic>) {
      argChatId = args['chatId'] as String?;
      argOtherUid = (args['otherUserId'] ?? args['workerId']) as String?;
      argName = args['name'] as String?;
      argRole = args['role'] as String?;
      argPhoto = args['photoUrl'] as String?;
    } else if (args is String) {
      if (args.contains('_')) {
        argChatId = args;
        final parts = args.split('_');
        argOtherUid = parts.firstWhere((p) => p != myUid, orElse: () => '');
      } else {
        argOtherUid = args;
      }
    }

    final db = FirebaseFirestore.instance;
    final chatSvc = ChatService();
    final biz = ref.read(currentBusinessModelProvider).value;

    String? resolvedChatId = argChatId;
    if ((resolvedChatId == null || resolvedChatId.isEmpty) &&
        argOtherUid != null &&
        argOtherUid.isNotEmpty) {
      resolvedChatId = await chatSvc.getOrCreateChatRoom(
        myUid,
        argOtherUid,
        myName: biz?.companyName,
        otherName: argName,
        jobTitle: argRole,
        myRole: 'business',
        otherRole: 'worker',
      );
    } else if (resolvedChatId != null && resolvedChatId.isNotEmpty) {
      final snap = await db.collection('chats').doc(resolvedChatId).get();
      if (snap.exists) {
        final data = snap.data() ?? {};
        final participants = List<String>.from(data['participants'] ?? []);
        argOtherUid ??=
            participants.firstWhere((p) => p != myUid, orElse: () => '');
        final names = (data['participantNames'] as Map?) ?? {};
        argName ??= names[argOtherUid]?.toString();
        argRole ??= data['jobTitle']?.toString();
      }
    }

    if (argOtherUid != null && argOtherUid.isNotEmpty) {
      try {
        final wDoc = await db.collection('workers').doc(argOtherUid).get();
        final wData = wDoc.data();
        if (wData != null) {
          argName ??= (wData['fullName'] ?? wData['name'])?.toString();
          argRole ??= (wData['specialty'] ?? wData['category'])?.toString();
          argPhoto ??= wData['photoUrl']?.toString();
        }
      } catch (_) {}

      _userSub = db.collection('users').doc(argOtherUid).snapshots().listen(
        (uSnap) {
          final data = uSnap.data();
          if (!mounted || data == null) return;
          final ts = data['lastSeenAt'] as Timestamp?;
          _otherLastSeen = ts?.toDate();
          if (_otherName == 'Worker' &&
              (data['name']?.toString().trim().isNotEmpty ?? false)) {
            _otherName = data['name'].toString().trim();
          }
          if ((_otherPhotoUrl == null || _otherPhotoUrl!.isEmpty) &&
              data['photoUrl'] != null) {
            _otherPhotoUrl = data['photoUrl'].toString();
          }
          _notifyUi();
        },
      );
    }

    if (!mounted) return;
    _chatId = resolvedChatId;
    _otherUid = argOtherUid;
    if (argName != null && argName.trim().isNotEmpty) {
      _otherName = argName.trim();
    }
    if (argRole != null && argRole.trim().isNotEmpty) {
      _otherRole = argRole.trim();
    }
    _otherPhotoUrl = argPhoto;
    _loadingRoom = false;
    _notifyUi();

    if (resolvedChatId != null && resolvedChatId.isNotEmpty) {
      chatSvc.markChatAsRead(resolvedChatId, myUid);
      ref.read(businessServiceProvider).touchLastSeen(myUid);

      _messagesSub = db
          .collection('chats')
          .doc(resolvedChatId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .snapshots()
          .listen((snap) {
        if (!mounted) return;
        final docs = snap.docs;
        final parsed =
            docs.map(MessageModel.fromFirestore).toList().reversed.toList();
        _liveMessages = parsed;
        if (_oldestDoc == null && docs.isNotEmpty) {
          _oldestDoc = docs.last;
          _hasMoreOlder = docs.length >= 30;
        }
        _notifyUi();
        chatSvc.markChatAsRead(resolvedChatId!, myUid);
      });
    }
  }

  Future<void> _loadOlderMessages() async {
    if (_loadingOlder || !_hasMoreOlder || _chatId == null || _oldestDoc == null) {
      return;
    }
    _loadingOlder = true;
    _notifyUi();
    try {
      final snap = await FirebaseFirestore.instance
          .collection('chats')
          .doc(_chatId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .startAfterDocument(_oldestDoc!)
          .limit(30)
          .get();
      if (!mounted) return;
      final docs = snap.docs;
      final parsed =
          docs.map(MessageModel.fromFirestore).toList().reversed.toList();
      _olderMessages.insertAll(0, parsed);
      if (docs.isNotEmpty) _oldestDoc = docs.last;
      _hasMoreOlder = docs.length >= 30;
      _loadingOlder = false;
      _notifyUi();
    } catch (_) {
      _loadingOlder = false;
      _notifyUi();
    }
  }

  Future<void> _sendText() async {
    final text = messageController.text.trim();
    if (text.isEmpty || _chatId == null || _sending) return;
    final myUid = ref.read(firebaseUserProvider).value?.uid ?? '';
    final biz = ref.read(currentBusinessModelProvider).value;
    if (myUid.isEmpty) return;

    _sending = true;
    _notifyUi();
    messageController.clear();
    try {
      await ref.read(businessServiceProvider).sendBusinessChatMessage(
            chatId: _chatId!,
            myUid: myUid,
            myName: biz?.companyName ?? 'Business',
            otherUid: _otherUid ?? '',
            text: text,
          );
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send: $e')),
        );
      }
    } finally {
      _sending = false;
      _notifyUi();
    }
  }

  Future<void> _attachAndSendImage() async {
    if (_chatId == null || _sending) return;
    final File? file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file == null || !mounted) return;

    final myUid = ref.read(firebaseUserProvider).value?.uid ?? '';
    final biz = ref.read(currentBusinessModelProvider).value;
    if (myUid.isEmpty) return;

    _sending = true;
    _notifyUi();
    try {
      await ref.read(businessServiceProvider).sendBusinessChatMessage(
            chatId: _chatId!,
            myUid: myUid,
            myName: biz?.companyName ?? 'Business',
            otherUid: _otherUid ?? '',
            text: messageController.text.trim(),
            imageFile: file,
            cloudinary: ref.read(cloudinaryServiceProvider),
          );
      messageController.clear();
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image send failed: $e')),
        );
      }
    } finally {
      _sending = false;
      _notifyUi();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  bool get _isOnline {
    if (_otherLastSeen == null) return false;
    return DateTime.now().difference(_otherLastSeen!).inMinutes < 2;
  }

  String get _statusText {
    if (_isOnline) return 'Online';
    if (_otherLastSeen == null) return 'Offline';
    final dt = _otherLastSeen!;
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return 'Last seen $hour:$minute $ampm';
  }

  void _showContactModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ContactModal(
        name: _otherName,
        role: _otherRole,
        photoUrl: _otherPhotoUrl,
        lastSeenText: _statusText,
        isOnline: _isOnline,
      ),
    );
  }

  @override
  void dispose() {
    _messagesSub?.cancel();
    _userSub?.cancel();
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_businessChatTickProvider);
    final strings = ref.watch(appStringsProvider);
    final myUid = ref.watch(firebaseUserProvider).value?.uid ?? '';
    final seenIds = <String>{};
    final allMessages = <MessageModel>[];
    for (final m in [..._olderMessages, ..._liveMessages]) {
      if (seenIds.add(m.id)) allMessages.add(m);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                ChatAppBar(
                  onTap: _showContactModal,
                  name: _otherName,
                  role: _otherRole,
                  photoUrl: _otherPhotoUrl,
                  statusText: _statusText,
                  isOnline: _isOnline,
                ),
                Expanded(
                  child: _loadingRoom
                      ? const Center(child: CircularProgressIndicator())
                      : allMessages.isEmpty
                          ? Center(
                              child: Text(
                                strings.isUrdu
                                    ? 'بات چیت شروع کریں'
                                    : 'Start a conversation',
                                style: const TextStyle(
                                  color: Colors.blueGrey,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: scrollController,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              itemCount:
                                  allMessages.length + (_hasMoreOlder ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (_hasMoreOlder && index == 0) {
                                  return Center(
                                    child: TextButton(
                                      onPressed: _loadingOlder
                                          ? null
                                          : _loadOlderMessages,
                                      child: _loadingOlder
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text('Load older messages'),
                                    ),
                                  );
                                }
                                final msgIndex =
                                    _hasMoreOlder ? index - 1 : index;
                                final msg = allMessages[msgIndex];
                                return MessageBubble(
                                  text: msg.text,
                                  imageUrl: msg.imageUrl,
                                  time: msg.timestamp?.toDate() ?? DateTime.now(),
                                  isMe: msg.senderId == myUid,
                                );
                              },
                            ),
                ),
                ChatInput(
                  controller: messageController,
                  onSend: _sendText,
                  onAttachImage: _attachAndSendImage,
                  isSending: _sending,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
