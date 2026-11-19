import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/business/chat_screen.dart';
import 'package:sahulatgher/theme/app_color.dart';

class ChatAppBar extends ConsumerWidget {
  final VoidCallback onTap;
  final String? name;
  final String? role;

  const ChatAppBar({
    super.key,
    required this.onTap,
    this.name,
    this.role,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final effectiveName = name ?? (strings.isUrdu ? 'عمران شیخ' : 'Imran Sheikh');
    final effectiveRole = role ?? (strings.isUrdu ? 'الیکٹریشن' : 'Electrician');

    String initials = 'IS';
    final parts = effectiveName.trim().split(' ');
    if (parts.length >= 2) {
      initials = '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts.first.isNotEmpty) {
      initials = parts.first[0].toUpperCase();
    }

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: AppColors.navy, size: 22),
          ),

          const SizedBox(width: 6),

          GestureDetector(
            onTap: onTap,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.navy,
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$effectiveName — $effectiveRole',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.isUrdu ? 'آخری بار دیکھا گیا 2:30 PM' : 'Last seen 2:30 PM',
                    style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const MessageBubble({super.key, required this.message});

  String formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${time.hour >= 12 ? 'PM' : 'AM'}';
  }

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: isMe ? AppColors.green : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft: Radius.circular(isMe ? 17 : 5),
            bottomRight: Radius.circular(isMe ? 5 : 17),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.message,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: isMe ? Colors.white : AppColors.navy,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              formatTime(message.time),
              style: TextStyle(
                fontSize: 10,
                color: isMe ? Colors.white70 : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatInput extends ConsumerWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const ChatInput({super.key, required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 42),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F1F1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: strings.typeAMessage,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 11,
                    ),
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textGrey,
                    ),
                  ),
                  onSubmitted: (_) => onSend(),
                ),
              ),
            ),

            const SizedBox(width: 8),

            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: AppColors.navy,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContactModal extends ConsumerWidget {
  const ContactModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 15, 24, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const SizedBox(height: 25),

          const CircleAvatar(
            radius: 38,
            backgroundColor: AppColors.navy,
            child: Text(
              'IS',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            strings.isUrdu ? 'عمران شیخ' : 'Imran Sheikh',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            strings.isUrdu ? 'الیکٹریشن' : 'Electrician',
            style: const TextStyle(color: AppColors.textGrey, fontSize: 14),
          ),

          const SizedBox(height: 22),

          const Divider(),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.work_outline, color: AppColors.green),
            title: Text(strings.serviceProvider),
            subtitle: Text(strings.isUrdu ? 'الیکٹریشن' : 'Electrician'),
          ),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.circle, color: AppColors.green, size: 12),
            title: Text(strings.lastSeen),
            subtitle: const Text('2:30 PM'),
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ref.read(chatModalProvider.notifier).close();
                Navigator.pop(context);
              },
              child: Text(strings.close),
            ),
          ),
        ],
      ),
    );
  }
}
