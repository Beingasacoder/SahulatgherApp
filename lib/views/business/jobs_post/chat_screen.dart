import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/views/widgets/business_widgets/chat_widget.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController messageController = TextEditingController();

  final ScrollController scrollController = ScrollController();

  void sendMessage() {
    final message = messageController.text.trim();

    if (message.isEmpty) return;

    ref.read(chatProvider.notifier).sendMessage(message);

    messageController.clear();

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

  void showContactModal() {
    ref.read(chatModalProvider.notifier).open();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider);

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    String? workerName;
    String? workerRole;
    if (routeArgs is Map<String, dynamic>) {
      workerName = routeArgs['name'] as String?;
      workerRole = routeArgs['role'] as String?;
    } else if (routeArgs is String) {
      workerName = routeArgs;
    }

    // Listen to modal state separately.
    ref.listen<bool>(chatModalProvider, (previous, next) {
      if (next) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => const ContactModal(),
        ).whenComplete(() {
          ref.read(chatModalProvider.notifier).close();
        });
      }
    });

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
                // Header
                ChatAppBar(
                  onTap: showContactModal,
                  name: workerName,
                  role: workerRole,
                ),

              // Messages
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return MessageBubble(message: messages[index]);
                  },
                ),
              ),

              // Bottom input
              ChatInput(controller: messageController, onSend: sendMessage),
            ],
          ),
        ),
      ),
    ),
  );
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
