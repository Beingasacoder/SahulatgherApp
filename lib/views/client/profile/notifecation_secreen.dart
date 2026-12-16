import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/routes/notification_router.dart';
import 'package:sahulatgher/models/profile/notifecation_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/profile/profile_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/notifecation.dart';

final _dueContractInvoiceNotificationsProvider =
    FutureProvider.autoDispose<List<NotificationModel>>((ref) async {
  final uid = ref.watch(firebaseUserProvider).value?.uid;
  if (uid == null || uid.isEmpty) return const [];
  final snap = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('contractInvoices')
      .where('status', isEqualTo: 'due')
      .limit(10)
      .get();

  final cutoff = DateTime.now().add(const Duration(days: 3));
  final items = <NotificationModel>[];
  for (final d in snap.docs) {
    final data = d.data();
    final dueTs = data['dueDate'] as Timestamp?;
    if (dueTs == null || dueTs.toDate().isAfter(cutoff)) continue;
    final titleStr = (data['title'] ?? 'Monthly Invoice').toString();
    final amount = (data['amount'] as num?)?.toInt() ?? 0;
    items.add(
      NotificationModel(
        id: 'synthetic_${d.id}',
        type: 'invoiceDue',
        refId: d.id,
        title: 'Monthly payment due',
        message: '$titleStr (Rs $amount) is due soon.',
        time: 'Due soon',
        urduTitle: 'ماہانہ ادائیگی واجب الادا ہے',
        urduMessage: '$titleStr (روپے $amount) کی ادائیگی جلد واجب الادا ہے۔',
        urduTime: 'جلد واجب الادا',
        icon: Icons.receipt_long_outlined,
        iconColor: AppColors.orange,
        iconBg: const Color(0xFFFFF7ED),
        isUnread: true,
      ),
    );
  }
  return items;
});

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseNotifications = ref.watch(notificationProvider);
    final syntheticDue =
        ref.watch(_dueContractInvoiceNotificationsProvider).value ?? const [];
    final notifications = [...syntheticDue, ...baseNotifications];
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
                      final isSynthetic =
                          item.id?.startsWith('synthetic_') == true;
                      final baseIdx = index - syntheticDue.length;

                      return NotificationCard(
                        item: item,
                        onTap: () {
                          if (!isSynthetic && baseIdx >= 0) {
                            ref
                                .read(notificationProvider.notifier)
                                .markAsRead(baseIdx);
                          }
                          if (item.type != null && item.type!.isNotEmpty) {
                            NotificationRouter.route(
                              rootContext: context,
                              type: item.type!,
                              refId: item.refId,
                              switchTab: (_) {},
                            );
                          }
                        },
                        onDelete: () {
                          if (!isSynthetic && baseIdx >= 0) {
                            ref
                                .read(notificationProvider.notifier)
                                .deleteNotification(baseIdx);
                          }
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
