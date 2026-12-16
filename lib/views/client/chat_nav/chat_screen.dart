import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/chat_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/chat_nav/chat_model.dart';
import 'package:sahulatgher/models/firebase/message_model.dart';
import 'package:sahulatgher/models/worker_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/chat/chat_viewmodel.dart';
import 'package:sahulatgher/views/widgets/chat_nav/chat_widget.dart';

class _ChatInitNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => true;

  void setInitializing(bool value) => state = value;
}

final _chatInitProvider =
    NotifierProvider.autoDispose<_ChatInitNotifier, bool>(
  _ChatInitNotifier.new,
);

class ChatScreen extends ConsumerStatefulWidget {
  final String? chatId;
  final String? otherUserId;
  final String name;
  final String? bookingId;
  final String? jobTitle;
  final bool isOnline;
  final String? photoUrl;

  const ChatScreen({
    super.key,
    this.chatId,
    this.otherUserId,
    this.name = 'Worker',
    this.bookingId,
    this.jobTitle,
    this.isOnline = true,
    this.photoUrl,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _activeChatId = '';
  String _otherUserId = '';
  late String _displayName;
  String? _otherPhotoUrl;

  @override
  void initState() {
    super.initState();
    _displayName = widget.name;
    _activeChatId = widget.chatId ?? '';
    _otherUserId = widget.otherUserId ?? '';
    _otherPhotoUrl = widget.photoUrl;
    WidgetsBinding.instance.addPostFrameCallback((_) => _initRoom());
  }

  Future<void> _initRoom() async {
    final myUid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (myUid.isEmpty) {
      if (mounted) {
        ref.read(_chatInitProvider.notifier).setInitializing(false);
      }
      return;
    }

    final chatService = ref.read(chatServiceProvider);
    try {
      if (_otherUserId.isEmpty && _activeChatId.contains('_')) {
        final parts = _activeChatId.split('_');
        _otherUserId = parts.firstWhere((id) => id != myUid,
            orElse: () => parts.length > 1 ? parts.last : '');
      }

      if (_otherPhotoUrl == null && _otherUserId.isNotEmpty) {
        final uDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(_otherUserId)
            .get();
        if (uDoc.exists) {
          final p = (uDoc.data()?['photoUrl'] ?? uDoc.data()?['profilePicUrl'])
              ?.toString()
              .trim();
          if (p != null && p.isNotEmpty) {
            _otherPhotoUrl = p;
          }
        }
        if (_otherPhotoUrl == null) {
          final wDoc = await FirebaseFirestore.instance
              .collection('workers')
              .doc(_otherUserId)
              .get();
          if (wDoc.exists) {
            final p = (wDoc.data()?['photoUrl'] ?? wDoc.data()?['profilePicUrl'])
                ?.toString()
                .trim();
            if (p != null && p.isNotEmpty) {
              _otherPhotoUrl = p;
            }
          }
        }
      }

      if (ChatService.isGenericName(_displayName)) {
        if (_activeChatId.isNotEmpty) {
          try {
            final cDoc = await FirebaseFirestore.instance
                .collection('chats')
                .doc(_activeChatId)
                .get();
            if (cDoc.exists) {
              final names =
                  cDoc.data()?['participantNames'] as Map<String, dynamic>?;
              final n = names?[_otherUserId]?.toString().trim();
              if (n != null && n.isNotEmpty && !ChatService.isGenericName(n)) {
                _displayName = n;
              }
            }
          } catch (_) {}
        }
        if (ChatService.isGenericName(_displayName) &&
            _otherUserId.isNotEmpty) {
          final real = await chatService.resolvePersonName(_otherUserId,
              roleHint: 'worker', bookingId: widget.bookingId);
          if (real != null && real.isNotEmpty) {
            _displayName = real;
          }
        }
      }

      if (_otherUserId.isNotEmpty) {
        final myProfile = ref.read(currentUserProfileProvider).value;
        final myName = myProfile?.name;
        final resolvedId = await chatService.getOrCreateChatRoom(
          myUid,
          _otherUserId,
          bookingId: widget.bookingId,
          myName: myName,
          otherName: _displayName,
          jobTitle: widget.jobTitle,
          myRole: 'client',
          otherRole: 'worker',
        );
        _activeChatId = resolvedId;
      }

      if (_activeChatId.isNotEmpty) {
        await chatService.markChatAsRead(_activeChatId, myUid);
        if (!ChatService.isGenericName(_displayName) &&
            _otherUserId.isNotEmpty) {
          FirebaseFirestore.instance
              .collection('chats')
              .doc(_activeChatId)
              .update({
            'participantNames.$_otherUserId': _displayName,
          }).catchError((_) {});
        }
      }
    } catch (_) {}

    if (mounted) {
      ref.read(_chatInitProvider.notifier).setInitializing(false);
    }
  }

  String get _initials {
    final parts = _displayName
        .split('(')
        .first
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);

    final letters = parts.take(2).map((part) => part[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  String _formatTime(Timestamp? ts) {
    final dt = ts?.toDate() ?? DateTime.now();
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _activeChatId.isEmpty) return;

    final myUid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (myUid.isEmpty) return;

    _controller.clear();

    await ref.read(chatServiceProvider).sendMessage(
          _activeChatId,
          MessageModel(
            id: '',
            senderId: myUid,
            senderRole: 'client',
            text: text,
          ),
          receiverId: _otherUserId.isNotEmpty ? _otherUserId : null,
        );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openOtherUserProfile() async {
    if (_otherUserId.isEmpty) return;
    final strings = ref.read(appStringsProvider);

    try {
      final wDoc = await FirebaseFirestore.instance
          .collection('workers')
          .doc(_otherUserId)
          .get();

      if (wDoc.exists && mounted) {
        final d = wDoc.data() ?? {};
        final name = (d['name'] ?? _displayName).toString().trim();
        final profession =
            (d['profession'] ?? d['category'] ?? 'Worker').toString().trim();
        final ratingVal = (d['ratingAvg'] ?? d['rating'] ?? 0).toDouble();
        final reviewsCount = (d['reviewsCount'] ?? 0).toString();
        final exp = (d['experienceYears'] ?? d['experience'] ?? 1).toString();
        final completed = (d['completedJobs'] ?? 0).toString();
        final rate = (d['hourlyRate'] ?? d['dailyRate'] ?? d['price'] ?? 800)
            .toString();
        final photo = (d['photoUrl'] ?? d['profilePicUrl'] ?? _otherPhotoUrl)
            ?.toString()
            .trim();
        final ver = d['verification'] as Map<String, dynamic>? ?? {};
        final badges = <String>[
          if (ver['cnicVerified'] == true || d['isVerified'] == true)
            'CNIC Verified',
          if (ver['policeVerified'] == true) 'Police Certified',
        ];
        final parts = name
            .split(RegExp(r'\s+'))
            .where((p) => p.isNotEmpty)
            .take(2)
            .map((p) => p[0].toUpperCase())
            .join();

        final model = WorkerDetailModel(
          workerId: _otherUserId,
          name: name.isNotEmpty ? name : _displayName,
          initials: parts.isNotEmpty ? parts : _initials,
          profession: profession.isNotEmpty ? profession : 'Worker',
          rating: ratingVal.toStringAsFixed(1),
          totalReviews: reviewsCount,
          experience: '$exp yrs',
          completedJobs: completed,
          price: rate,
          photoUrl: (photo != null && photo.isNotEmpty) ? photo : null,
          verificationBadges:
              badges.isNotEmpty ? badges : const ['Verified Worker'],
          review: const WorkerReviewModel(
            customerName: 'Client',
            initials: 'CL',
            rating: '0.0',
            date: '',
            comment: '',
          ),
        );

        Navigator.of(context, rootNavigator: true).pushNamed(
          AppRoutes.clientWorkerDetail,
          arguments: {
            'worker': model,
            'hideActions': true,
          },
        );
        return;
      }

      final uDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_otherUserId)
          .get();
      if (!mounted) return;
      final ud = uDoc.data() ?? {};
      final uName = (ud['name'] ?? _displayName).toString().trim();
      final uCity = (ud['city'] ?? ud['area'] ?? '').toString().trim();
      final uRole = (ud['role'] ?? 'User').toString().trim();

      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChatAvatar(
                  initials: _initials,
                  size: 68,
                  imageUrl: _otherPhotoUrl,
                ),
                const SizedBox(height: 12),
                Text(
                  uName.isNotEmpty ? uName : _displayName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  uCity.isNotEmpty ? '$uRole • $uCity' : uRole,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(strings.isUrdu ? 'بند کریں' : 'Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myUid = ref.watch(firebaseUserProvider).value?.uid ?? '';
    final isInitializing = ref.watch(_chatInitProvider);
    final avatarSize = Responsive.wp(context, 9.5).clamp(36.0, 48.0);
    final messagesAsync = (!isInitializing && _activeChatId.isNotEmpty)
        ? ref.watch(chatMessagesProvider(_activeChatId))
        : const AsyncValue<List<MessageModel>>.data([]);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: InkWell(
          onTap: _openOtherUserProfile,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                ChatAvatar(
                  initials: _initials,
                  size: avatarSize,
                  imageUrl: _otherPhotoUrl,
                ),
                SizedBox(width: Responsive.wp(context, 2.5)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 17),
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      if (widget.isOnline)
                        Text(
                          ref.watch(appStringsProvider).isUrdu
                              ? 'آن لائن'
                              : 'Online',
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 13),
                            fontWeight: FontWeight.w500,
                            color: AppColors.green,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ref.watch(_chatInitProvider)
                      ? const Center(child: CircularProgressIndicator())
                      : messagesAsync.when(
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (_, __) => Center(
                            child: Text(
                              ref.watch(appStringsProvider).isUrdu
                                  ? 'پیغامات لوڈ نہیں ہو سکے'
                                  : 'Could not load messages',
                              style: const TextStyle(color: AppColors.textGrey),
                            ),
                          ),
                          data: (fbMessages) {
                            if (fbMessages.isEmpty) {
                              return Center(
                                child: Text(
                                  ref.watch(appStringsProvider).isUrdu
                                      ? 'بات چیت شروع کریں'
                                      : 'Say hello and start chatting',
                                  style: const TextStyle(
                                      color: AppColors.textGrey),
                                ),
                              );
                            }

                            return ListView.separated(
                              controller: _scrollController,
                              padding: EdgeInsets.symmetric(
                                horizontal:
                                    Responsive.horizontalPadding(context),
                                vertical: Responsive.hp(context, 2),
                              ),
                              itemCount: fbMessages.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: Responsive.hp(context, 1.8)),
                              itemBuilder: (context, index) {
                                final m = fbMessages[index];
                                final isSent = (m.senderRole != null &&
                                        m.senderRole!.isNotEmpty)
                                    ? (m.senderRole == 'client')
                                    : (m.senderId == myUid &&
                                        (_otherUserId.isEmpty ||
                                            m.senderId != _otherUserId));
                                final msg = ChatMessageModel(
                                  text: m.text,
                                  time: _formatTime(m.timestamp),
                                  kind: isSent
                                      ? MessageKind.sent
                                      : MessageKind.received,
                                );
                                return ChatMessageBubble(message: msg);
                              },
                            );
                          },
                        ),
                ),
                ChatInputBar(controller: _controller, onSend: _sendMessage),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
