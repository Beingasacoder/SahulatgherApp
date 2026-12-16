import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/chat_nav/chat_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

class ChatAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final String? imageUrl;

  const ChatAvatar({
    super.key,
    required this.initials,
    required this.size,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final hasImg = imageUrl != null &&
        (imageUrl!.startsWith('http://') || imageUrl!.startsWith('https://'));

    if (hasImg) {
      return ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(),
        ),
      );
    }

    return _buildFallback();
  }

  Widget _buildFallback() {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.orange,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class ChatMessageBubble extends ConsumerWidget {
  final ChatMessageModel message;

  const ChatMessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final isSent = message.kind == MessageKind.sent;
    final isSystem = message.kind == MessageKind.system;

    Color backgroundColor = const Color(0xFFEDEEF0);
    Color textColor = AppColors.navy;
    Color timeColor = AppColors.textGrey;

    if (isSent) {
      backgroundColor = AppColors.green;
      textColor = Colors.white;
      timeColor = Colors.white70;
    } else if (isSystem) {
      backgroundColor = const Color(0xFFFFF4DC);
    }

    final radius = Radius.circular(width * 0.05);
    final smallRadius = Radius.circular(width * 0.015);

    return Align(
      alignment: isSent ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width * (isSystem ? 0.7 : 0.78)),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.04,
            vertical: width * 0.03,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: radius,
              topRight: radius,
              bottomLeft: isSent ? radius : smallRadius,
              bottomRight: isSent ? smallRadius : radius,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message.localizedText(isUrdu),
                style: TextStyle(
                  fontSize: (width / 375 * 15).clamp(13.0, 19.0),
                  height: 1.35,
                  color: textColor,
                ),
              ),
              SizedBox(height: width * 0.012),
              Text(
                message.localizedTime(isUrdu),
                style: TextStyle(
                  fontSize: (width / 375 * 12).clamp(11.0, 15.0),
                  color: timeColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatInputBar extends ConsumerWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final strings = ref.watch(appStringsProvider);

    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.03,
        vertical: width * 0.025,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              minLines: 1,
              maxLines: 4,
              style: TextStyle(
                fontSize: (width / 375 * 15).clamp(13.0, 19.0),
                color: AppColors.navy,
              ),
              decoration: InputDecoration(
                hintText: strings.isUrdu
                    ? 'پیغام لکھیں...'
                    : 'Type a message...',
                filled: true,
                fillColor: const Color(0xFFEDEEF0),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: width * 0.05,
                  vertical: width * 0.03,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(width: width * 0.025),
          GestureDetector(
            onTap: onSend,
            child: Container(
              width: width * 0.12,
              height: width * 0.12,
              decoration: const BoxDecoration(
                color: AppColors.navy,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.send, size: width * 0.055, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
