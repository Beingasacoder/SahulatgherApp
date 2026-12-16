import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/chat/worker_chat_list.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/chat/chat_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/support_ticket_guard.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/views/support/support_ticket_chat_screen.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/chat/massage_list.dart';
import 'package:sahulatgher/views/worker/dashbord/chat/chat_screen.dart';

class WorkerMessagesListScreen extends ConsumerWidget {
  const WorkerMessagesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chats = ref.watch(filteredWorkerChatsProvider);
    final strings = ref.watch(appStringsProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const WorkerMessagesHeader(),

            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                16,
                horizontalPadding,
                12,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: WorkerChatSearchBar(
                    onChanged: (value) {
                      ref.read(workerChatSearchProvider.notifier).state = value;
                    },
                  ),
                ),
              ),
            ),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Builder(
                    builder: (context) {
                      final myUid =
                          ref.watch(firebaseUserProvider).value?.uid ?? '';
                      final tickets = ref
                              .watch(activeSupportTicketsProvider(myUid))
                              .value ??
                          const [];

                      if (chats.isEmpty && tickets.isEmpty) {
                        return Center(
                          child: Text(
                            strings.isUrdu
                                ? 'کوئی چیٹ موجود نہیں'
                                : 'No chats found',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        );
                      }

                      final totalCount = tickets.length + chats.length;
                      return ListView.separated(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                        ),
                        itemCount: totalCount,
                        separatorBuilder: (_, __) => const Divider(
                          height: 1,
                          color: Color(0xFFF1F5F9),
                        ),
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

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 6, horizontal: 4),
                              onTap: () {
                                Navigator.push(
                                  context,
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
                                radius: 24,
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
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              subtitle: Text(
                                latestMsg,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.navy,
                              ),
                            );
                          }

                          final chat = chats[index - tickets.length];
                          return WorkerChatListTile(
                            chat: chat,
                            onLongPress: () {
                              _showDeleteChatBottomSheet(
                                context,
                                ref,
                                chat,
                                strings,
                              );
                            },
                            onTap: () {
                              ref
                                  .read(workerChatListProvider.notifier)
                                  .markAsRead(chat.id);

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WorkerChatDetailScreen(
                                    chatId: chat.id,
                                    otherUserId: chat.otherUserId,
                                    clientName: chat.name,
                                    photoUrl: chat.photoUrl,
                                    jobTitle: strings.isUrdu
                                        ? (chat.urduRole ?? chat.role)
                                        : chat.role,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteChatBottomSheet(
    BuildContext context,
    WidgetRef ref,
    WorkerChatListModel chat,
    AppStrings strings,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  strings.isUrdu ? 'چیٹ ڈیلیٹ کریں؟' : 'Delete Chat?',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.isUrdu
                      ? 'کیا آپ واقعی "${chat.name}" کے ساتھ یہ مکمل چیٹ ڈیلیٹ کرنا چاہتے ہیں؟ یہ عمل واپس نہیں ہو سکتا۔'
                      : 'Are you sure you want to delete the entire conversation with "${chat.name}"? This action cannot be undone.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          strings.isUrdu ? 'منسوخ کریں' : 'Cancel',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          ref
                              .read(workerChatListProvider.notifier)
                              .removeChat(chat.id);
                          await ref
                              .read(chatServiceProvider)
                              .deleteChatRoom(chat.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  strings.isUrdu
                                      ? 'چیٹ کامیابی سے ڈیلیٹ ہو گئی ہے'
                                      : 'Chat deleted successfully',
                                ),
                                backgroundColor: Colors.red.shade700,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          strings.isUrdu ? 'ڈیلیٹ کریں' : 'Delete',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
