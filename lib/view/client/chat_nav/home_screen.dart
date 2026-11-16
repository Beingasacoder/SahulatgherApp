import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/chat_nav_provider/chat_nav.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/chat_nav/home_widget.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chats = ref.watch(chatProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.splashBackground,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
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
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
              itemCount: chats.length,
              separatorBuilder: (_, __) =>
                  SizedBox(height: Responsive.hp(context, 1.4)),
              itemBuilder: (context, index) {
                final chat = chats[index];

                return ChatTile(
                  chat: chat,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.clientChat,
                      arguments: chat.name,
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
