import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/Worker_dashbord.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/chat%20widget/massage_list.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/chat%20screen/chat_screen.dart';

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
                  child: chats.isEmpty
                      ? Center(
                          child: Text(
                            strings.isUrdu ? 'کوئی چیٹ موجود نہیں' : 'No chats found',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                          ),
                          itemCount: chats.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: Color(0xFFF1F5F9),
                          ),
                          itemBuilder: (context, index) {
                            final chat = chats[index];

                            return WorkerChatListTile(
                              chat: chat,
                              onTap: () {
                                ref
                                    .read(workerChatListProvider.notifier)
                                    .markAsRead(chat.id);

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => WorkerChatDetailScreen(
                                      clientName: chat.name,
                                      jobTitle: strings.isUrdu
                                          ? (chat.urduRole ?? chat.role)
                                          : chat.role,
                                    ),
                                  ),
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
}
