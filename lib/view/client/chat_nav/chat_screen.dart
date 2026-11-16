import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/chat_nav_provider/chat_nav.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/chat_nav_model.dart/chat_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/chat_nav/chat_widget.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String name;
  final bool isOnline;

  const ChatScreen({
    super.key,
    this.name = 'Muhammad Asif',
    this.isOnline = true,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String get _initials {
    final parts = widget.name
        .split('(')
        .first
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);

    final letters = parts.take(2).map((part) => part[0].toUpperCase()).join();

    return letters.isEmpty ? '?' : letters;
  }

  void _sendMessage() {
    final text = _controller.text.trim();

    if (text.isEmpty) return;

    ref.read(chatMessageProvider.notifier).sendMessage(text);
    _controller.clear();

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

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessageProvider);

    final avatarSize = Responsive.wp(context, 9.5).clamp(36.0, 48.0);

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
        title: Row(
          children: [
            ChatAvatar(initials: _initials, size: avatarSize),
            SizedBox(width: Responsive.wp(context, 2.5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.name,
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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                      vertical: Responsive.hp(context, 2),
                    ),
                    itemCount: messages.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: Responsive.hp(context, 1.8)),
                    itemBuilder: (context, index) {
                      final ChatMessageModel message = messages[index];

                      return ChatMessageBubble(message: message);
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
