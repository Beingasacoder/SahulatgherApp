import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/chat_service.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/utils/chat_time_helper.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/message_model.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/chat/worker_chat_massages.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/chat/chat_viewmodel.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/chat/chat_massages.dart';

class _WorkerChatTickNotifier extends AutoDisposeNotifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final _workerChatTickProvider =
    NotifierProvider.autoDispose<_WorkerChatTickNotifier, int>(
  _WorkerChatTickNotifier.new,
);

class WorkerChatDetailScreen extends ConsumerStatefulWidget {
  final String? chatId;
  final String? otherUserId;
  final String? bookingId;
  final String clientName;
  final String jobTitle;
  final String? photoUrl;

  const WorkerChatDetailScreen({
    super.key,
    this.chatId,
    this.otherUserId,
    this.bookingId,
    this.clientName = 'Client',
    this.jobTitle = 'Service Request',
    this.photoUrl,
  });

  @override
  ConsumerState<WorkerChatDetailScreen> createState() =>
      _WorkerChatDetailScreenState();
}

class _WorkerChatDetailScreenState
    extends ConsumerState<WorkerChatDetailScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _activeChatId = '';
  String? _targetReceiverId;
  late String _resolvedClientName = widget.clientName;
  String? _clientPhotoUrl;
  bool _roomReady = false;

  @override
  void initState() {
    super.initState();
    _activeChatId = widget.chatId ?? '';
    _targetReceiverId = widget.otherUserId;
    _clientPhotoUrl = widget.photoUrl;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initChatIfNeeded();
    });
  }

  Future<void> _initChatIfNeeded() async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    if ((_targetReceiverId == null || _targetReceiverId!.isEmpty) &&
        _activeChatId.contains('_')) {
      final parts = _activeChatId.split('_');
      _targetReceiverId = parts.firstWhere((p) => p != user.uid,
          orElse: () => parts.length > 1 ? parts.last : '');
    }

    if (ChatService.isGenericName(_resolvedClientName) &&
        _activeChatId.isNotEmpty) {
      try {
        final cDoc = await FirebaseFirestore.instance
            .collection('chats')
            .doc(_activeChatId)
            .get();
        if (cDoc.exists) {
          final names =
              cDoc.data()?['participantNames'] as Map<String, dynamic>?;
          if (_targetReceiverId != null && names != null) {
            final n = names[_targetReceiverId]?.toString().trim();
            if (n != null && n.isNotEmpty && !ChatService.isGenericName(n)) {
              _resolvedClientName = n;
            }
          }
        }
      } catch (_) {}
    }

    if ((ChatService.isGenericName(_resolvedClientName) ||
            isHouseholdCategory(_resolvedClientName)) &&
        _targetReceiverId != null &&
        _targetReceiverId!.isNotEmpty) {
      final real = await ref.read(chatServiceProvider).resolvePersonName(
            _targetReceiverId!,
            roleHint: 'client',
            bookingId: widget.bookingId,
          );
      if (real != null && real.isNotEmpty) {
        _resolvedClientName = real;
      }
    }

    if (ChatService.isGenericName(_resolvedClientName) &&
        widget.bookingId != null &&
        widget.bookingId!.isNotEmpty) {
      try {
        final bDoc = await FirebaseFirestore.instance
            .collection('bookings')
            .doc(widget.bookingId)
            .get();
        if (bDoc.exists) {
          final n = (bDoc.data()?['customerName'] ?? bDoc.data()?['clientName'])
              ?.toString()
              .trim();
          if (n != null && n.isNotEmpty && !ChatService.isGenericName(n)) {
            _resolvedClientName = n;
          }
        }
      } catch (_) {}
    }

    if (ChatService.isGenericName(_resolvedClientName) &&
        _targetReceiverId != null &&
        _targetReceiverId!.isNotEmpty) {
      try {
        final bSnap = await FirebaseFirestore.instance
            .collection('bookings')
            .where('clientId', isEqualTo: _targetReceiverId)
            .limit(1)
            .get();
        if (bSnap.docs.isNotEmpty) {
          final n = (bSnap.docs.first.data()['customerName'] ??
                  bSnap.docs.first.data()['clientName'])
              ?.toString()
              .trim();
          if (n != null && n.isNotEmpty && !ChatService.isGenericName(n)) {
            _resolvedClientName = n;
          }
        }
      } catch (_) {}
    }

    if (_targetReceiverId != null && _targetReceiverId!.isNotEmpty) {
      final chatSvc = ref.read(chatServiceProvider);
      if (_activeChatId.isEmpty) {
        _activeChatId = chatSvc.chatId(user.uid, _targetReceiverId!);
      }
      try {
        _activeChatId = await chatSvc.getOrCreateChatRoom(
          user.uid,
          _targetReceiverId!,
          bookingId: widget.bookingId,
          otherName: _resolvedClientName,
          jobTitle: widget.jobTitle,
          myRole: 'worker',
          otherRole: 'client',
        );
      } catch (_) {}
    }

    if (_activeChatId.isNotEmpty) {
      await ref
          .read(chatServiceProvider)
          .markChatAsRead(_activeChatId, user.uid);
      _roomReady = true;
    }

    if (_clientPhotoUrl == null &&
        _targetReceiverId != null &&
        _targetReceiverId!.isNotEmpty) {
      try {
        final uDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(_targetReceiverId)
            .get();
        if (uDoc.exists) {
          final p = (uDoc.data()?['photoUrl'] ??
                  uDoc.data()?['profilePicUrl'] ??
                  uDoc.data()?['avatarUrl'] ??
                  uDoc.data()?['imageUrl'])
              ?.toString()
              .trim();
          if (p != null && p.isNotEmpty) {
            _clientPhotoUrl = p;
          }
        }
        if (_clientPhotoUrl == null || _clientPhotoUrl!.isEmpty) {
          final bDoc = await FirebaseFirestore.instance
              .collection('businesses')
              .doc(_targetReceiverId)
              .get();
          if (bDoc.exists) {
            final p = (bDoc.data()?['logoUrl'] ?? bDoc.data()?['photoUrl'])
                ?.toString()
                .trim();
            if (p != null && p.isNotEmpty) {
              _clientPhotoUrl = p;
            }
          }
        }
      } catch (_) {}
    }

    if (mounted) {
      ref.read(_workerChatTickProvider.notifier).bump();
    }

    if (_activeChatId.isNotEmpty &&
        _targetReceiverId != null &&
        _targetReceiverId!.isNotEmpty &&
        !ChatService.isGenericName(_resolvedClientName) &&
        !isHouseholdCategory(_resolvedClientName)) {
      FirebaseFirestore.instance.collection('chats').doc(_activeChatId).update({
        'participantNames.${_targetReceiverId!}': _resolvedClientName,
      }).catchError((_) {});
    }
  }

  Future<void> _openClientProfile(
      BuildContext context, AppStrings strings) async {
    final uid = _targetReceiverId?.trim() ?? '';
    Map<String, dynamic> userData = {};
    Map<String, dynamic> bizData = {};
    if (uid.isNotEmpty) {
      try {
        final uDoc =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (uDoc.exists) userData = uDoc.data() ?? {};
        if (userData.isEmpty) {
          final bDoc = await FirebaseFirestore.instance
              .collection('businesses')
              .doc(uid)
              .get();
          if (bDoc.exists) bizData = bDoc.data() ?? {};
        }
      } catch (_) {}
    }

    if (!context.mounted) return;
    final isUrdu = strings.isUrdu;
    final name = (userData['name'] ??
            userData['fullName'] ??
            bizData['companyName'] ??
            _resolvedClientName)
        .toString()
        .trim();
    final phone =
        (userData['phone'] ?? bizData['phone'] ?? '').toString().trim();
    final city = (userData['city'] ?? bizData['city'] ?? '').toString().trim();
    final address = (userData['address'] ?? '').toString().trim();
    final photo = (userData['photoUrl'] ??
            userData['profilePicUrl'] ??
            bizData['logoUrl'] ??
            _clientPhotoUrl ??
            '')
        .toString()
        .trim();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final initial = name.isNotEmpty ? name[0].toUpperCase() : 'C';
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                ClipOval(
                  child: (photo.startsWith('http://') ||
                          photo.startsWith('https://'))
                      ? Image.network(
                          photo,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => CircleAvatar(
                            radius: 36,
                            backgroundColor:
                                AppColors.navy.withValues(alpha: 0.1),
                            child: Text(
                              initial,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        )
                      : CircleAvatar(
                          radius: 36,
                          backgroundColor:
                              AppColors.navy.withValues(alpha: 0.1),
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 12),
                Text(
                  name.isNotEmpty ? name : (isUrdu ? 'کلائنٹ' : 'Client'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    bizData.isNotEmpty
                        ? (isUrdu ? 'بزنس' : 'Business')
                        : (isUrdu ? 'کلائنٹ' : 'Client'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (phone.isNotEmpty)
                  ListTile(
                    dense: true,
                    leading:
                        const Icon(Icons.phone_outlined, color: AppColors.navy),
                    title: Text(isUrdu ? 'فون نمبر' : 'Phone'),
                    subtitle: Text(phone),
                  ),
                if (city.isNotEmpty)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.location_city_outlined,
                        color: AppColors.navy),
                    title: Text(isUrdu ? 'شہر' : 'City'),
                    subtitle: Text(city),
                  ),
                if (address.isNotEmpty)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.location_on_outlined,
                        color: AppColors.navy),
                    title: Text(isUrdu ? 'پتہ' : 'Address'),
                    subtitle: Text(address),
                  ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => LocationNativeService.dialPhone(phone),
                      icon: const Icon(Icons.phone_outlined),
                      label: Text(isUrdu ? 'کال کریں' : 'Call Client'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final message = _textController.text.trim();
    if (message.isEmpty) return;

    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    if (_activeChatId.isEmpty) {
      if (_targetReceiverId != null && _targetReceiverId!.isNotEmpty) {
        final effectiveName = _resolvedClientName.isNotEmpty
            ? _resolvedClientName
            : widget.clientName;
        _activeChatId = await ref.read(chatServiceProvider).getOrCreateChatRoom(
              user.uid,
              _targetReceiverId!,
              bookingId: widget.bookingId,
              otherName: effectiveName,
              jobTitle: widget.jobTitle,
              myRole: 'worker',
              otherRole: 'client',
            );
        if (mounted) ref.read(_workerChatTickProvider.notifier).bump();
      } else {
        return;
      }
    }

    _textController.clear();

    await ref.read(chatServiceProvider).sendMessage(
          _activeChatId,
          MessageModel(
            id: '',
            senderId: user.uid,
            senderRole: 'worker',
            text: message,
          ),
          receiverId: _targetReceiverId,
        );

    _scrollToBottom();
  }

  void _onMessageLongPress(WorkerChatMessageModel message) {
    final strings = ref.read(appStringsProvider);
    final isUrdu = strings.isUrdu;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading:
                      const Icon(Icons.copy_rounded, color: AppColors.navy),
                  title: Text(
                    isUrdu ? 'میسج کاپی کریں' : 'Copy Message',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    Clipboard.setData(ClipboardData(text: message.text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isUrdu
                              ? 'میسج کاپی ہو گیا ہے'
                              : 'Message copied to clipboard',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded,
                      color: Color(0xFFDC2626)),
                  title: Text(
                    isUrdu ? 'میسج ڈیلیٹ کریں' : 'Delete Message',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dCtx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        title: Text(
                            isUrdu ? 'میسج ڈیلیٹ کریں؟' : 'Delete Message?'),
                        content: Text(
                          isUrdu
                              ? 'کیا آپ واقعی اس میسج کو ڈیلیٹ کرنا چاہتے ہیں؟'
                              : 'Are you sure you want to delete this message?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dCtx, false),
                            child: Text(isUrdu ? 'منسوخ' : 'Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(dCtx, true),
                            child: Text(
                              isUrdu ? 'ڈیلیٹ کریں' : 'Delete',
                              style: const TextStyle(
                                color: Color(0xFFDC2626),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true && mounted) {
                      await ref
                          .read(chatServiceProvider)
                          .deleteMessage(_activeChatId, message.id);

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isUrdu
                                  ? 'میسج ڈیلیٹ کر دیا گیا ہے'
                                  : 'Message deleted successfully',
                            ),
                            backgroundColor: AppColors.navy,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_workerChatTickProvider);
    final strings = ref.watch(appStringsProvider);
    final user = ref.watch(firebaseUserProvider).value;
    final myUid = user?.uid ?? '';

    if (_activeChatId.isEmpty &&
        widget.otherUserId != null &&
        widget.otherUserId!.isNotEmpty &&
        myUid.isNotEmpty) {
      _activeChatId =
          ref.read(chatServiceProvider).chatId(myUid, widget.otherUserId!);
    }

    final watchChatId = _roomReady ? _activeChatId : '';
    final messagesAsync = watchChatId.isNotEmpty
        ? ref.watch(chatMessagesProvider(watchChatId))
        : const AsyncValue.data(<MessageModel>[]);

    final rawMessages = messagesAsync.value ?? [];
    final messages = rawMessages.map((m) {
      final isWorkerMsg = (m.senderRole != null && m.senderRole!.isNotEmpty)
          ? (m.senderRole == 'worker')
          : (m.senderId == myUid &&
              (_targetReceiverId == null ||
                  _targetReceiverId!.isEmpty ||
                  m.senderId != _targetReceiverId));
      return WorkerChatMessageModel(
        id: m.id,
        text: m.text,
        time: ChatTimeHelper.formatBubbleTimestamp(m.timestamp, isUrdu: false),
        urduTime:
            ChatTimeHelper.formatBubbleTimestamp(m.timestamp, isUrdu: true),
        isMe: isWorkerMsg,
      );
    }).toList();

    if (watchChatId.isNotEmpty) {
      ref.listen(
        chatMessagesProvider(watchChatId),
        (prev, next) {
          if (next.hasValue &&
              (prev?.value?.length ?? 0) != next.value!.length) {
            if (myUid.isNotEmpty) {
              ref.read(chatServiceProvider).markChatAsRead(watchChatId, myUid);
            }
            _scrollToBottom();
          }
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          WorkerChatDetailHeader(
            clientName: _resolvedClientName,
            clientPhotoUrl: _clientPhotoUrl,
            jobTitle: isHouseholdCategory(widget.jobTitle)
                ? (strings.isUrdu ? 'ماہانہ معاہدہ' : 'Monthly Contract')
                : widget.jobTitle,
            onBack: () => Navigator.pop(context),
            onProfileTap: () => _openClientProfile(context, strings),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: Responsive.contentMaxWidth(context),
                ),
                child: messages.isEmpty
                    ? Center(
                        child: Text(
                          strings.isUrdu
                              ? 'گفتگو شروع کرنے کے لیے میسج بھیجیں'
                              : 'Send a message to start conversation',
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.all(
                          Responsive.horizontalPadding(context),
                        ),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          return WorkerChatMessageBubble(
                            message: msg,
                            onLongPress: () => _onMessageLongPress(msg),
                          );
                        },
                      ),
              ),
            ),
          ),
          WorkerChatInputField(
            controller: _textController,
            onSend: _sendMessage,
            onSubmitted: (_) => _sendMessage(),
          ),
        ],
      ),
    );
  }
}
