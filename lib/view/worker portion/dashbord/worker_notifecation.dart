import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/Dashbord_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/worker_notifecation.dart';

class WorkerNotificationsScreen extends ConsumerWidget {
  const WorkerNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(workerNotificationProvider);
    final notifier = ref.read(workerNotificationProvider.notifier);
    final strings = ref.watch(appStringsProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: WorkerNotificationsHeader(
                  onBack: () => Navigator.maybePop(context),
                  onMarkAllRead: () {
                    notifier.markAllAsRead();

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(strings.allNotificationsMarkedRead),
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: notifications.isEmpty
                      ? Center(
                          child: Text(
                            strings.noNotificationsAvailable,
                            style: const TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.all(horizontalPadding),
                          itemCount: notifications.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final notification = notifications[index];

                            return WorkerNotificationCard(
                              notification: notification,
                              onTap: () {
                                notifier.markAsRead(notification.id);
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
