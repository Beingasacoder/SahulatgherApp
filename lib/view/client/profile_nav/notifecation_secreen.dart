import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/profile_nav_provider/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/profile_nav_widget/notifecation.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final strings = ref.watch(appStringsProvider);

    final hPadding = Responsive.wp(context, 4);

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
          strings.notifications,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 19),
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          if (unreadCount > 0)
            IconButton(
              tooltip: strings.markAllAsRead,
              icon: const Icon(Icons.done_all),
              onPressed: () {
                ref.read(notificationProvider.notifier).markAllAsRead();
              },
            )
          else
            IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: notifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.notifications_none,
                          size: 55,
                          color: AppColors.textGrey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          strings.noNotificationsYet,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(hPadding),
                    itemCount: notifications.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: Responsive.hp(context, 1.6)),
                    itemBuilder: (context, index) {
                      final item = notifications[index];

                      return NotificationCard(
                        item: item,
                        onTap: () {
                          ref
                              .read(notificationProvider.notifier)
                              .markAsRead(index);
                        },
                        onDelete: () {
                          ref
                              .read(notificationProvider.notifier)
                              .deleteNotification(index);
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
