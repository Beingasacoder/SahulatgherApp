import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/notification_router.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/models/firebase/notification_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/business/business_badges_provider.dart';
import 'package:sahulatgher/viewmodels/business/business_nav_provider.dart';
import 'package:sahulatgher/views/widgets/business_widgets/profile_and_settings.dart';

class _BusinessAlertsUiState {
  final List<NotificationModel> syntheticAlerts;
  final List<Map<String, dynamic>> broadcasts;
  final bool loadingExtras;

  const _BusinessAlertsUiState({
    this.syntheticAlerts = const [],
    this.broadcasts = const [],
    this.loadingExtras = true,
  });
}

class _BusinessAlertsUiNotifier
    extends AutoDisposeNotifier<_BusinessAlertsUiState> {
  @override
  _BusinessAlertsUiState build() => const _BusinessAlertsUiState();

  void setLoaded({
    required List<NotificationModel> syntheticAlerts,
    required List<Map<String, dynamic>> broadcasts,
  }) {
    state = _BusinessAlertsUiState(
      syntheticAlerts: syntheticAlerts,
      broadcasts: broadcasts,
      loadingExtras: false,
    );
  }

  void stopLoading() {
    state = _BusinessAlertsUiState(
      syntheticAlerts: state.syntheticAlerts,
      broadcasts: state.broadcasts,
      loadingExtras: false,
    );
  }
}

final _businessAlertsUiProvider = NotifierProvider.autoDispose<
    _BusinessAlertsUiNotifier, _BusinessAlertsUiState>(
  _BusinessAlertsUiNotifier.new,
);

class BusinessAlertsScreen extends ConsumerStatefulWidget {
  const BusinessAlertsScreen({super.key});

  @override
  ConsumerState<BusinessAlertsScreen> createState() =>
      _BusinessAlertsScreenState();
}

class _BusinessAlertsScreenState extends ConsumerState<BusinessAlertsScreen> {
  @override
  void initState() {
    super.initState();
    _loadExtras();
  }

  Future<void> _loadExtras() async {
    final uid = ref.read(firebaseUserProvider).value?.uid;
    if (uid == null || uid.isEmpty) {
      if (mounted) {
        ref.read(_businessAlertsUiProvider.notifier).stopLoading();
      }
      return;
    }
    final svc = ref.read(businessServiceProvider);
    try {
      final synth = await svc.getSyntheticBusinessAlerts(uid);
      final broadcasts = await svc.getLatestBroadcasts(limit: 10);
      if (mounted) {
        ref.read(_businessAlertsUiProvider.notifier).setLoaded(
              syntheticAlerts: synth,
              broadcasts: broadcasts,
            );
      }
    } catch (_) {
      if (mounted) {
        ref.read(_businessAlertsUiProvider.notifier).stopLoading();
      }
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'newApplication':
        return Icons.person_add_alt_1_outlined;
      case 'staffAttendance':
        return Icons.event_available_outlined;
      case 'hired':
        return Icons.handshake_outlined;
      case 'contractRenewal':
        return Icons.autorenew;
      case 'invoiceOverdue':
        return Icons.warning_amber_rounded;
      case 'paymentVerified':
        return Icons.verified_outlined;
      case 'newMessage':
        return Icons.chat_bubble_outline;
      case 'verificationApproved':
        return Icons.verified;
      case 'verificationRejected':
        return Icons.error_outline;
      case 'broadcast':
        return Icons.campaign_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'verificationApproved':
      case 'paymentVerified':
      case 'hired':
        return AppColors.green;
      case 'invoiceOverdue':
      case 'verificationRejected':
        return Colors.red;
      case 'contractRenewal':
        return AppColors.orange;
      case 'newMessage':
      case 'newApplication':
        return AppColors.navy;
      default:
        return AppColors.navy;
    }
  }

  String _formatTime(Timestamp? ts, bool isUrdu) {
    if (ts == null) return isUrdu ? 'ابھی' : 'Just now';
    final dt = ts.toDate();
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return isUrdu ? 'ابھی' : 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Future<void> _onTapNotification(NotificationModel n) async {
    final uid = ref.read(firebaseUserProvider).value?.uid ?? '';
    if (!n.id.startsWith('synth_') && !n.isRead && uid.isNotEmpty) {
      ref.read(businessServiceProvider).markNotificationRead(uid, n.id);
    }

    final nav = ref.read(businessShellNavProvider);
    final rootCtx = Navigator.of(context, rootNavigator: true).context;
    NotificationRouter.routeBusiness(
      rootContext: rootCtx,
      type: n.type,
      refId: n.refId,
      switchTab: (i) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).popUntil((r) => r.isFirst);
        }
        nav.select(i);
      },
      openInTab: (tab, route, {Object? args}) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).popUntil((r) => r.isFirst);
        }
        nav.openInTab(tab, route, args: args);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final uid = ref.watch(firebaseUserProvider).value?.uid ?? '';
    final notifsAsync = ref.watch(businessNotificationsStreamProvider);
    final stored = notifsAsync.value ?? const <NotificationModel>[];
    final hasUnread = stored.any((n) => !n.isRead);

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek = startOfToday.subtract(const Duration(days: 7));

    final allItems = <NotificationModel>[
      ...ref.watch(_businessAlertsUiProvider).syntheticAlerts,
      ...stored,
    ];

    final todayItems = <NotificationModel>[];
    final weekItems = <NotificationModel>[];
    final prevItems = <NotificationModel>[];

    for (final item in allItems) {
      final dt = item.createdAt?.toDate() ?? now;
      if (!dt.isBefore(startOfToday)) {
        todayItems.add(item);
      } else if (!dt.isBefore(startOfWeek)) {
        weekItems.add(item);
      } else {
        prevItems.add(item);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BusinessAccountContainer(
          child: Column(
            children: [
              BusinessAccountHeader(title: strings.notificationsAndAlerts),
              if (hasUnread)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () => ref
                            .read(businessServiceProvider)
                            .markAllNotificationsRead(uid),
                        child: Text(
                          strings.isUrdu
                              ? 'سب پڑھا ہوا قرار دیں'
                              : 'Mark all read',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadExtras,
                  child: (notifsAsync.isLoading &&
                          ref.watch(_businessAlertsUiProvider).loadingExtras)
                      ? const Center(child: CircularProgressIndicator())
                      : (allItems.isEmpty &&
                              ref
                                  .watch(_businessAlertsUiProvider)
                                  .broadcasts
                                  .isEmpty)
                          ? ListView(
                              children: [
                                const SizedBox(height: 120),
                                Center(
                                  child: Text(
                                    strings.isUrdu
                                        ? 'کوئی اطلاع نہیں ہے'
                                        : 'No notifications yet.',
                                    style: const TextStyle(
                                        color: Colors.blueGrey, fontSize: 13),
                                  ),
                                ),
                              ],
                            )
                          : ListView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              children: [
                                if (todayItems.isNotEmpty)
                                  _section(strings.today, todayItems),
                                if (weekItems.isNotEmpty)
                                  _section(strings.thisWeek, weekItems),
                                if (prevItems.isNotEmpty)
                                  _section(strings.previous, prevItems),
                                if (ref
                                    .watch(_businessAlertsUiProvider)
                                    .broadcasts
                                    .isNotEmpty)
                                  _broadcastSection(
                                    strings.isUrdu
                                        ? 'ایڈمن اعلانات'
                                        : 'Admin Announcements',
                                    ref
                                        .watch(_businessAlertsUiProvider)
                                        .broadcasts,
                                  ),
                              ],
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<NotificationModel> alerts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BusinessSectionTitle(title),
        ...alerts.map((alert) {
          final color = _colorForType(alert.type);
          final icon = _iconForType(alert.type);
          final unread = !alert.isRead;
          return GestureDetector(
            onTap: () => _onTapNotification(alert),
            child: Container(
              margin: const EdgeInsets.only(bottom: 7),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: unread ? const Color(0xFFF6FAF7) : Colors.white,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: unread
                      ? AppColors.green.withValues(alpha: 0.35)
                      : const Color(0xFFE2E6EA),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: color.withValues(alpha: 0.09),
                    child: Icon(icon, size: 18, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                alert.title,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                            if (unread)
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: AppColors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alert.body,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.blueGrey,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTime(alert.createdAt,
                              ref.read(appStringsProvider).isUrdu),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _broadcastSection(
    String title,
    List<Map<String, dynamic>> broadcasts,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BusinessSectionTitle(title),
        ...broadcasts.map((b) {
          final ts = b['createdAt'] as Timestamp?;
          return Container(
            margin: const EdgeInsets.only(bottom: 7),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: const Color(0xFFE2E6EA)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.navy.withValues(alpha: 0.09),
                  child: const Icon(
                    Icons.campaign_outlined,
                    size: 18,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (b['title'] ?? 'Announcement').toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (b['body'] ?? b['message'] ?? '').toString(),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.blueGrey,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatTime(ts, ref.read(appStringsProvider).isUrdu),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
