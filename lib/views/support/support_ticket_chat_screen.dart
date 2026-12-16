import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/chat_time_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

final _supportAdminNameProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, adminUid) async {
  if (adminUid.isEmpty) return null;
  try {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(adminUid)
        .get();
    final data = doc.data() ?? {};
    final n = (data['name'] ?? data['fullName'] ?? data['displayName'] ?? '')
        .toString()
        .trim();
    return n.isNotEmpty ? n : null;
  } catch (_) {
    return null;
  }
});

final _supportTicketDocProvider = StreamProvider.autoDispose
    .family<DocumentSnapshot<Map<String, dynamic>>, String>((ref, ticketId) {
  return FirebaseFirestore.instance
      .collection('supportTickets')
      .doc(ticketId)
      .snapshots();
});

final _supportTicketMessagesProvider = StreamProvider.autoDispose
    .family<QuerySnapshot<Map<String, dynamic>>, String>((ref, ticketId) {
  return FirebaseFirestore.instance
      .collection('supportTickets')
      .doc(ticketId)
      .collection('messages')
      .snapshots();
});

class _SupportChatSendingNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setSending(bool value) => state = value;
}

final _supportChatSendingProvider =
    NotifierProvider.autoDispose<_SupportChatSendingNotifier, bool>(
  _SupportChatSendingNotifier.new,
);

class SupportTicketChatScreen extends ConsumerStatefulWidget {
  final String ticketId;
  final String? initialCategory;
  final String? initialAdminName;

  const SupportTicketChatScreen({
    super.key,
    required this.ticketId,
    this.initialCategory,
    this.initialAdminName,
  });

  @override
  ConsumerState<SupportTicketChatScreen> createState() =>
      _SupportTicketChatScreenState();
}

class _SupportTicketChatScreenState
    extends ConsumerState<SupportTicketChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String myUid, String myName, String myRole) async {
    final text = _controller.text.trim();
    final sending = ref.read(_supportChatSendingProvider);
    if (text.isEmpty || sending || myUid.isEmpty) return;

    ref.read(_supportChatSendingProvider.notifier).setSending(true);
    _controller.clear();
    try {
      final ticketRef = FirebaseFirestore.instance
          .collection('supportTickets')
          .doc(widget.ticketId);
      await ticketRef.collection('messages').add({
        'senderId': myUid,
        'senderName': myName,
        'senderRole': myRole,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await ticketRef.update({
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }).catchError((_) {});
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_supportChatSendingProvider.notifier).setSending(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final user = FirebaseAuth.instance.currentUser;
    final myUid = user?.uid ?? '';
    final profile = ref.watch(currentUserProfileProvider).value;
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final business = ref.watch(currentBusinessModelProvider).value;
    final isSuspended = isAccountSuspended(
      userStatus: profile?.status,
      workerStatus: worker?.status ?? business?.verification.status,
    );
    final myName = (profile?.name?.trim().isNotEmpty ?? false)
        ? profile!.name!.trim()
        : (user?.displayName ?? 'User');
    final myRole = profile?.role ?? 'worker';
    final maxWidth = Responsive.contentMaxWidth(context);
    final sending = ref.watch(_supportChatSendingProvider);
    final ticketSnap = ref.watch(_supportTicketDocProvider(widget.ticketId));
    final ticketData = ticketSnap.value?.data() ?? {};

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Builder(
        builder: (context) {
          final category = (ticketData['category'] ??
                  widget.initialCategory ??
                  'Support Ticket')
              .toString()
              .trim();
          final status = (ticketData['status'] ?? 'open')
              .toString()
              .trim()
              .toLowerCase();
          final description =
              (ticketData['description'] ?? '').toString().trim();
          final directAdminReply =
              (ticketData['adminReply'] ?? ticketData['reply'] ?? '')
                  .toString()
                  .trim();
          final adminUid = (ticketData['adminId'] ??
                  ticketData['assignedTo'] ??
                  ticketData['assignedAdminId'] ??
                  ticketData['reviewedBy'] ??
                  '')
              .toString()
              .trim();
          final resolvedAdminFromUsers = adminUid.isNotEmpty
              ? ref.watch(_supportAdminNameProvider(adminUid)).value
              : null;
          final rawAdminName = (ticketData['adminName'] ??
                  ticketData['assignedAdminName'] ??
                  ticketData['responderName'] ??
                  resolvedAdminFromUsers ??
                  widget.initialAdminName ??
                  '')
              .toString()
              .trim();
          final adminName = rawAdminName.isNotEmpty
              ? rawAdminName
              : (isUrdu ? 'ایڈمن سپورٹ' : 'Admin Support');
          final suspendedAtTs = ticketData['suspendedAt'] as Timestamp?;
          final ticketCreatedAt = ticketData['createdAt'] as Timestamp?;
          final closedBySuspension = ticketData['closedBySuspension'] == true ||
              (isSuspended &&
                  suspendedAtTs != null &&
                  ticketCreatedAt != null &&
                  ticketCreatedAt.compareTo(suspendedAtTs) <= 0);
          final isTicketSuspended =
              status == 'suspended' || ticketData['suspended'] == true;
          final isResolved = status == 'resolved' ||
              status == 'closed' ||
              ticketData['resolvedAt'] != null ||
              ticketData['closedAt'] != null;
          final isClosed = closedBySuspension ||
              isTicketSuspended ||
              isResolved ||
              status == 'rejected';
          if (isClosed && _controller.text.isNotEmpty) {
            _controller.clear();
          }
          final displayStatus = isTicketSuspended
              ? 'suspended'
              : (isClosed
                  ? (status == 'rejected' ? 'rejected' : 'closed')
                  : status);

          return Scaffold(
            backgroundColor: const Color(0xFFF8F9FA),
            appBar: AppBar(
              backgroundColor: AppColors.splashBackground,
              foregroundColor: Colors.white,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              elevation: 0,
              titleSpacing: 0,
              title: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    child: Text(
                      adminName[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          adminName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isClosed
                          ? Colors.white.withValues(alpha: 0.18)
                          : AppColors.green.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      displayStatus.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            body: Builder(
              builder: (context) {
                final msgSnap =
                    ref.watch(_supportTicketMessagesProvider(widget.ticketId));
                final rawDocs = [...(msgSnap.value?.docs ?? const [])];
                rawDocs.sort((a, b) {
                  final aTs = a.data()['createdAt'];
                  final bTs = b.data()['createdAt'];
                  final aMs =
                      aTs is Timestamp ? aTs.millisecondsSinceEpoch : 0;
                  final bMs =
                      bTs is Timestamp ? bTs.millisecondsSinceEpoch : 0;
                  return aMs.compareTo(bMs);
                });

                final items = <({
                  String text,
                  bool isMe,
                  String senderLabel,
                  String time,
                })>[];

                final hasInitialInMsgs = rawDocs.any((d) =>
                    (d.data()['text'] ?? '').toString().trim() == description);
                if (description.isNotEmpty && !hasInitialInMsgs) {
                  items.add((
                    text: description,
                    isMe: true,
                    senderLabel: myName,
                    time: ChatTimeHelper.formatBubbleTimestamp(
                      ticketData['createdAt'] as Timestamp?,
                      isUrdu: isUrdu,
                    ),
                  ));
                }

                for (final d in rawDocs) {
                  final m = d.data();
                  final text = (m['text'] ?? '').toString().trim();
                  if (text.isEmpty) continue;
                  final senderId = (m['senderId'] ?? '').toString().trim();
                  final senderRole = (m['senderRole'] ?? '')
                      .toString()
                      .trim()
                      .toLowerCase();
                  final isMe = senderRole == 'admin'
                      ? false
                      : (senderId.isNotEmpty ? senderId == myUid : true);
                  final sName = (m['senderName'] ?? '').toString().trim();
                  items.add((
                    text: text,
                    isMe: isMe,
                    senderLabel: isMe
                        ? myName
                        : (sName.isNotEmpty ? sName : adminName),
                    time: ChatTimeHelper.formatBubbleTimestamp(
                      m['createdAt'] as Timestamp?,
                      isUrdu: isUrdu,
                    ),
                  ));
                }

                if (directAdminReply.isNotEmpty &&
                    !items
                        .any((i) => !i.isMe && i.text == directAdminReply)) {
                  items.add((
                    text: directAdminReply,
                    isMe: false,
                    senderLabel: adminName,
                    time: ChatTimeHelper.formatBubbleTimestamp(
                      ticketData['repliedAt'] as Timestamp? ??
                          ticketData['updatedAt'] as Timestamp?,
                      isUrdu: isUrdu,
                    ),
                  ));
                }

                final hasAdminReply = directAdminReply.isNotEmpty ||
                    ticketData['hasAdminReply'] == true ||
                    (ticketData['lastSenderRole'] ?? '')
                            .toString()
                            .trim()
                            .toLowerCase() ==
                        'admin' ||
                    items.any((i) => !i.isMe);
                final isAwaitingAdminReply = !isClosed && !hasAdminReply;

                return Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxWidth),
                          child: isClosed
                              ? Padding(
                                  padding: EdgeInsets.all(
                                    Responsive.horizontalPadding(context),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isTicketSuspended ||
                                                  closedBySuspension
                                              ? Icons.block_rounded
                                              : Icons
                                                  .check_circle_outline_rounded,
                                          size: 56,
                                          color: isTicketSuspended ||
                                                  closedBySuspension
                                              ? const Color(0xFFB91C1C)
                                              : AppColors.green,
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          isTicketSuspended ||
                                                  closedBySuspension
                                              ? (isUrdu
                                                  ? 'یہ سپورٹ ٹکٹ معطل کر کے بند کر دیا گیا ہے'
                                                  : 'This support ticket has been closed')
                                              : (status == 'rejected'
                                                  ? (isUrdu
                                                      ? 'یہ سپورٹ ٹکٹ مسترد/بند کر دیا گیا ہے'
                                                      : 'This support ticket was rejected and closed')
                                                  : (isUrdu
                                                      ? 'مسئلہ حل ہو گیا، ٹکٹ بند کر دیا گیا ہے'
                                                      : 'Issue resolved, ticket closed')),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.navy,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          isUrdu
                                              ? 'پرانے پیغامات صاف کر دیے گئے ہیں۔'
                                              : 'Previous chat messages have been cleared.',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        ElevatedButton(
                                          onPressed: () =>
                                              Navigator.maybePop(context),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.navy,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 24,
                                              vertical: 12,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          child: Text(
                                            isUrdu ? 'واپس جائیں' : 'Go Back',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : items.isEmpty
                                  ? Center(
                                      child: Text(
                                        isUrdu
                                            ? 'ایڈمن کو پیغام بھیجیں'
                                            : 'Send a message to Admin Support',
                                        style: const TextStyle(
                                          color: AppColors.textGrey,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                  controller: _scrollController,
                                  padding: EdgeInsets.all(
                                    Responsive.horizontalPadding(context),
                                  ),
                                  itemCount: items.length,
                                  itemBuilder: (context, index) {
                                    final item = items[index];
                                    return Align(
                                      alignment: item.isMe
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                      child: Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        constraints: BoxConstraints(
                                          maxWidth:
                                              MediaQuery.sizeOf(context).width *
                                                  0.76,
                                        ),
                                        decoration: BoxDecoration(
                                          color: item.isMe
                                              ? AppColors.navy
                                              : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: item.isMe
                                              ? null
                                              : Border.all(
                                                  color: AppColors.border),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (!item.isMe) ...[
                                              Text(
                                                item.senderLabel,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.green,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                            ],
                                            Text(
                                              item.text,
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: item.isMe
                                                    ? Colors.white
                                                    : AppColors.navy,
                                              ),
                                            ),
                                            if (item.time.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                item.time,
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  color: item.isMe
                                                      ? Colors.white70
                                                      : AppColors.textGrey,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),
                    if (isClosed || isAwaitingAdminReply)
                      Container(
                        width: double.infinity,
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: SafeArea(
                          top: false,
                          child: Text(
                            isClosed
                                ? (isTicketSuspended
                                    ? (isUrdu
                                        ? 'یہ سپورٹ ٹکٹ معطل کر کے بند کر دیا گیا ہے۔ آپ دوبارہ پیغام نہیں بھیج سکتے۔'
                                        : 'This support ticket has been suspended and ended. You cannot send messages.')
                                    : (status == 'rejected'
                                        ? (isUrdu
                                            ? 'یہ سپورٹ ٹکٹ مسترد/بند کر دیا گیا ہے۔'
                                            : 'This support ticket has been rejected/closed.')
                                        : (isUrdu
                                            ? 'یہ سپورٹ ٹکٹ بند کر دیا گیا ہے۔'
                                            : 'This support ticket is closed.')))
                                : (isUrdu
                                    ? 'ایڈمن کے جواب کا انتظار ہے۔ جواب آنے کے بعد چیٹ کھل جائے گی۔'
                                    : 'Waiting for Admin reply. Chat will open once Admin responds.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: isAwaitingAdminReply
                                  ? Colors.orange.shade800
                                  : AppColors.textGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    else
                  Container(
                    color: Colors.white,
                    padding: EdgeInsets.fromLTRB(
                      Responsive.horizontalPadding(context),
                      8,
                      Responsive.horizontalPadding(context),
                      10,
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) =>
                                  _sendMessage(myUid, myName, myRole),
                              decoration: InputDecoration(
                                hintText: isUrdu
                                    ? 'ایڈمن کو پیغام لکھیں...'
                                    : 'Message admin support...',
                                filled: true,
                                fillColor: const Color(0xFFF1F5F9),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            backgroundColor: AppColors.green,
                            child: IconButton(
                              onPressed: sending
                                  ? null
                                  : () => _sendMessage(myUid, myName, myRole),
                              icon: const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
