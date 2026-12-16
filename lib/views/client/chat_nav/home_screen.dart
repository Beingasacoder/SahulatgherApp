import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/chat_service.dart';
import 'package:sahulatgher/core/services/support_ticket_guard.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/chat_nav/home_chat.dart';
import 'package:sahulatgher/models/firebase/message_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/chat/chat_viewmodel.dart';
import 'package:sahulatgher/views/support/support_ticket_chat_screen.dart';
import 'package:sahulatgher/views/widgets/chat_nav/home_widget.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  String _formatChatTime(DateTime? dt) {
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  Future<void> _confirmDeleteChat(
    BuildContext context,
    WidgetRef ref,
    String chatId,
    String name,
  ) async {
    final isUrdu = ref.read(appStringsProvider).isUrdu;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isUrdu ? 'چیٹ حذف کریں؟' : 'Delete Chat?'),
        content: Text(
          isUrdu
              ? 'کیا آپ واقعی "$name" کے ساتھ چیٹ حذف کرنا چاہتے ہیں؟'
              : 'Are you sure you want to delete your chat with "$name"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isUrdu ? 'نہیں' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              isUrdu ? 'حذف کریں' : 'Delete',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(chatServiceProvider).deleteChatRoom(chatId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final myUid = ref.watch(firebaseUserProvider).value?.uid ?? '';
    final chatsAsync = ref.watch(myChatRoomsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.splashBackground,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          strings.messages,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: chatsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Text(
                  strings.isUrdu
                      ? 'چیٹ لوڈ نہیں ہو سکی'
                      : 'Failed to load messages',
                  style: const TextStyle(color: AppColors.textGrey),
                ),
              ),
              data: (rooms) {
                final tickets =
                    ref.watch(activeSupportTicketsProvider(myUid)).value ??
                        const [];

                if (rooms.isEmpty && tickets.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline,
                              size: 52,
                              color: AppColors.textGrey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              strings.isUrdu
                                  ? 'ابھی کوئی پیغام نہیں'
                                  : 'No messages yet',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final totalCount = tickets.length + rooms.length;
                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.all(
                          Responsive.horizontalPadding(context)),
                      itemCount: totalCount,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: Responsive.hp(context, 1.4)),
                      itemBuilder: (context, index) {
                        if (index < tickets.length) {
                          final tDoc = tickets[index];
                          final t = tDoc.data();
                          final cat =
                              (t['category'] ?? 'Support').toString().trim();
                          final adminName = (t['adminName'] ??
                                  t['assignedAdminName'] ??
                                  t['responderName'] ??
                                  '')
                              .toString()
                              .trim();
                          final displayAdmin = adminName.isNotEmpty
                              ? adminName
                              : (strings.isUrdu
                                  ? 'ایڈمن سپورٹ'
                                  : 'Admin Support');
                          final latestMsg = (t['adminReply'] ??
                                  t['reply'] ??
                                  t['lastMessage'] ??
                                  t['description'] ??
                                  '')
                              .toString()
                              .trim();

                          return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: const BorderSide(color: AppColors.border),
                              ),
                              onTap: () {
                                Navigator.of(context, rootNavigator: true).push(
                                  MaterialPageRoute(
                                    builder: (_) => SupportTicketChatScreen(
                                      ticketId: tDoc.id,
                                      initialCategory: cat,
                                      initialAdminName: displayAdmin,
                                    ),
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppColors.green.withValues(alpha: 0.14),
                                child: const Icon(
                                  Icons.support_agent_rounded,
                                  color: AppColors.green,
                                ),
                              ),
                              title: Text(
                                '$displayAdmin • $cat',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              subtitle: Text(
                                latestMsg,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.navy,
                              ),
                            ),
                          );
                        }

                        final room = rooms[index - tickets.length];
                        return _ClientChatRoomTile(
                          room: room,
                          myUid: myUid,
                          strings: strings,
                          onDelete: (chatId, name) =>
                              _confirmDeleteChat(context, ref, chatId, name),
                          formatChatTime: _formatChatTime,
                        );
                      },
                    );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ClientChatRoomTile extends ConsumerStatefulWidget {
  final ChatRoomModel room;
  final String myUid;
  final AppStrings strings;
  final Function(String chatId, String name) onDelete;
  final String Function(DateTime? dt) formatChatTime;

  const _ClientChatRoomTile({
    required this.room,
    required this.myUid,
    required this.strings,
    required this.onDelete,
    required this.formatChatTime,
  });

  @override
  ConsumerState<_ClientChatRoomTile> createState() =>
      _ClientChatRoomTileState();
}

class _ClientTileMetaState {
  final String name;
  final String? photoUrl;

  const _ClientTileMetaState({required this.name, this.photoUrl});

  _ClientTileMetaState copyWith({String? name, String? photoUrl}) {
    return _ClientTileMetaState(
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

class _ClientTileMetaNotifier
    extends AutoDisposeFamilyNotifier<_ClientTileMetaState, String> {
  @override
  _ClientTileMetaState build(String arg) =>
      const _ClientTileMetaState(name: 'Worker');

  void init({required String name, String? photoUrl}) {
    state = _ClientTileMetaState(name: name, photoUrl: photoUrl);
  }

  void setPhoto(String url) => state = state.copyWith(photoUrl: url);
  void setName(String name) => state = state.copyWith(name: name);
}

final _clientTileMetaProvider = NotifierProvider.autoDispose
    .family<_ClientTileMetaNotifier, _ClientTileMetaState, String>(
  _ClientTileMetaNotifier.new,
);

class _ClientChatRoomTileState extends ConsumerState<_ClientChatRoomTile> {
  static final Map<String, String> _nameCache = {};
  static final Map<String, String> _photoCache = {};
  late String _otherId;

  @override
  void initState() {
    super.initState();
    _otherId = widget.room.participants.firstWhere(
      (id) => id != widget.myUid,
      orElse: () => '',
    );
    if (_otherId.isEmpty && widget.room.id.contains('_')) {
      final parts = widget.room.id.split('_');
      _otherId = parts.firstWhere((p) => p != widget.myUid, orElse: () => '');
    }

    final cachedPhoto = _photoCache[_otherId];
    final rawName = widget.room.participantNames?[_otherId]?.trim() ?? '';
    final initialName = !ChatService.isGenericName(rawName)
        ? rawName
        : (_nameCache[_otherId] ?? 'Worker');
    if (!ChatService.isGenericName(rawName)) {
      _nameCache[_otherId] = rawName;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(_clientTileMetaProvider(widget.room.id).notifier).init(
            name: initialName,
            photoUrl: cachedPhoto,
          );
      if (cachedPhoto == null && _otherId.isNotEmpty) {
        _fetchPhoto();
      }
      if (ChatService.isGenericName(rawName)) {
        _fetchRealName();
      }
    });
  }

  Future<void> _fetchPhoto() async {
    if (_otherId.isEmpty) return;
    try {
      final uDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_otherId)
          .get();
      if (uDoc.exists) {
        final p = (uDoc.data()?['photoUrl'] ?? uDoc.data()?['profilePicUrl'])
            ?.toString()
            .trim();
        if (p != null && p.isNotEmpty && mounted) {
          _photoCache[_otherId] = p;
          ref
              .read(_clientTileMetaProvider(widget.room.id).notifier)
              .setPhoto(p);
          return;
        }
      }
      final wDoc = await FirebaseFirestore.instance
          .collection('workers')
          .doc(_otherId)
          .get();
      if (wDoc.exists) {
        final p = (wDoc.data()?['photoUrl'] ?? wDoc.data()?['profilePicUrl'])
            ?.toString()
            .trim();
        if (p != null && p.isNotEmpty && mounted) {
          _photoCache[_otherId] = p;
          ref
              .read(_clientTileMetaProvider(widget.room.id).notifier)
              .setPhoto(p);
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchRealName() async {
    if (_otherId.isEmpty) return;
    final real = await ref
        .read(chatServiceProvider)
        .resolvePersonName(_otherId, roleHint: 'worker');
    if (real != null && real.isNotEmpty && mounted) {
      _nameCache[_otherId] = real;
      ref.read(_clientTileMetaProvider(widget.room.id).notifier).setName(real);
      FirebaseFirestore.instance.collection('chats').doc(widget.room.id).set({
        'participantNames': {_otherId: real}
      }, SetOptions(merge: true)).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = ref.watch(_clientTileMetaProvider(widget.room.id));
    final resolvedName = meta.name;
    final photoUrl = meta.photoUrl;
    final displayTitle = (widget.room.jobTitle != null &&
            widget.room.jobTitle!.trim().isNotEmpty)
        ? '$resolvedName (${widget.room.jobTitle!.trim()})'
        : resolvedName;
    final unread = widget.room.unreadCounts?[widget.myUid] ?? 0;

    final chat = ChatModel(
      name: displayTitle,
      photoUrl: photoUrl,
      lastMessage: (widget.room.lastMessage ?? '').isNotEmpty
          ? widget.room.lastMessage!
          : (widget.strings.isUrdu
              ? 'بات چیت شروع کریں'
              : 'Start conversation'),
      time: widget.formatChatTime(widget.room.lastMessageTime?.toDate()),
      isUnread: unread > 0,
    );

    return ChatTile(
      chat: chat,
      onTap: () {
        Navigator.of(context, rootNavigator: true).pushNamed(
          AppRoutes.clientChat,
          arguments: {
            'chatId': widget.room.id,
            'otherUserId': _otherId,
            'photoUrl': photoUrl,
            'otherName': resolvedName,
            'bookingId': widget.room.bookingId,
            'jobTitle': widget.room.jobTitle,
          },
        );
      },
      onLongPress: () => widget.onDelete(widget.room.id, resolvedName),
    );
  }
}
