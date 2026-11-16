import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/Dashbord_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/chat%20widget/chat_massages.dart';

class WorkerChatDetailScreen extends ConsumerStatefulWidget {
  final String clientName;
  final String jobTitle;

  const WorkerChatDetailScreen({
    super.key,
    this.clientName = 'Ahmed Khan',
    this.jobTitle = 'Wiring Issue — Same Day',
  });

  @override
  ConsumerState<WorkerChatDetailScreen> createState() =>
      _WorkerChatDetailScreenState();
}

class _WorkerChatDetailScreenState
    extends ConsumerState<WorkerChatDetailScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final message = _textController.text.trim();

    if (message.isEmpty) return;

    ref.read(workerChatDetailProvider.notifier).sendMessage(message);
    _textController.clear();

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

  void _showCallMessage() {
    final strings = ref.read(appStringsProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.isUrdu
              ? 'کال کرنے کی سہولت جلد دستیاب ہوگی۔'
              : 'Calling feature will be available soon.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(workerChatDetailProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          WorkerChatDetailHeader(
            clientName: widget.clientName,
            jobTitle: widget.jobTitle,
            onBack: () => Navigator.pop(context),
            onCall: _showCallMessage,
          ),

          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: Responsive.contentMaxWidth(context),
                ),
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.all(
                    Responsive.horizontalPadding(context),
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return WorkerChatMessageBubble(message: messages[index]);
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
