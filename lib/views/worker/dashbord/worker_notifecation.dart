import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/dashbord_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_notifecation.dart';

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

                            return Dismissible(
                              key: Key(notification.id.isNotEmpty
                                  ? notification.id
                                  : 'notif_$index'),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) {
                                notifier.removeNotification(notification.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      strings.isUrdu
                                          ? 'نوٹیفکیشن ہٹا دیا گیا'
                                          : 'Notification removed',
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              child: WorkerNotificationCard(
                                notification: notification,
                                onTap: () {
                                  notifier.markAsRead(notification.id);
                                  final t =
                                      (notification.type ?? '').toLowerCase();
                                  if (t == 'applicationshortlisted' ||
                                      t == 'applicationinterview') {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.workerBids,
                                    );
                                  } else if (t == 'hired' ||
                                      t == 'employmentended') {
                                    Navigator.of(context, rootNavigator: true)
                                        .pushNamedAndRemoveUntil(
                                      AppRoutes.workerMainShell,
                                      (r) => false,
                                    );
                                  } else if (t == 'paymentreceived' ||
                                      t.contains('payment') ||
                                      t.contains('release')) {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.workerEarnings,
                                    );
                                  } else if (t.contains('booking') ||
                                      t.contains('bid') ||
                                      t.contains('dispute')) {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.workerMeriActiveJobs,
                                    );
                                  } else if (t.contains('message') ||
                                      t.contains('chat')) {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.workerMessages,
                                    );
                                  } else if (t.contains('review')) {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.workerReviews,
                                    );
                                  }
                                },
                              ),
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
