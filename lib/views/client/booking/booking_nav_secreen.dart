import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_provider.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/booking_nav_widget/my_booking_nav.dart';

final _clientHiringRequestsProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final uid = ref.watch(firebaseUserProvider).value?.uid;
  if (uid == null || uid.isEmpty) return Stream.value(const []);
  return FirebaseFirestore.instance
      .collection('hiringRequests')
      .where('clientId', isEqualTo: uid)
      .limit(15)
      .snapshots()
      .map((snap) {
    final list = snap.docs
        .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
        .toList();
    list.sort((a, b) {
      final aTs = a['createdAt'] as Timestamp?;
      final bTs = b['createdAt'] as Timestamp?;
      if (aTs == null && bTs == null) return 0;
      if (aTs == null) return 1;
      if (bTs == null) return -1;
      return bTs.compareTo(aTs);
    });
    return list.take(5).toList();
  });
});

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(myBookingProvider);
    final bookings = ref.watch(filteredBookingsProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          strings.myBookings,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),

                // Filter Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.horizontalPadding(context),
                  ),
                  child: Row(
                    children: [
                      BookingFilterTab(
                        title: strings.tabUpcoming,
                        isSelected: selectedTab == 0,
                        onTap: () =>
                            ref.read(myBookingProvider.notifier).changeTab(0),
                      ),
                      const SizedBox(width: 7),
                      BookingFilterTab(
                        title: strings.tabInProgress,
                        isSelected: selectedTab == 1,
                        onTap: () =>
                            ref.read(myBookingProvider.notifier).changeTab(1),
                      ),
                      const SizedBox(width: 7),
                      BookingFilterTab(
                        title: strings.tabAll,
                        isSelected: selectedTab == 2,
                        onTap: () =>
                            ref.read(myBookingProvider.notifier).changeTab(2),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Active Hiring Requests + Booking List
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final allHiringReqs =
                          ref.watch(_clientHiringRequestsProvider).value ??
                              const <Map<String, dynamic>>[];

                      final hiringReqs = allHiringReqs.where((req) {
                        final status =
                            (req['status'] ?? 'newRequest').toString();
                        final isClosed = status == 'closed' ||
                            status == 'cancelled' ||
                            status == 'completed';
                        final isAssignedOrConfirmed = !isClosed &&
                            (status == 'confirmed' ||
                                status == 'assigned' ||
                                (req['contractId'] ?? '')
                                    .toString()
                                    .trim()
                                    .isNotEmpty ||
                                (req['assignedWorkerId'] ?? '')
                                    .toString()
                                    .trim()
                                    .isNotEmpty);

                        if (selectedTab == 0) {
                          // Upcoming: pending / finding a worker (not yet assigned/confirmed, not closed)
                          return !isClosed && !isAssignedOrConfirmed;
                        } else if (selectedTab == 1) {
                          // In Progress: worker assigned / confirmed (active)
                          return isAssignedOrConfirmed;
                        }
                        // All tab
                        return true;
                      }).toList();

                      if (ref.watch(clientBookingsProvider).isLoading &&
                          bookings.isEmpty &&
                          hiringReqs.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (bookings.isEmpty && hiringReqs.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.navy.withValues(alpha: 0.06),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 34,
                                    color: AppColors.navy,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  strings.noBookingsFound,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.navy,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  selectedTab == 1
                                      ? (strings.isUrdu
                                          ? 'اس وقت کوئی بکنگ جاری نہیں ہے۔ نئی بکنگ کریں اور لائیو ٹریک کریں۔'
                                          : 'No active bookings right now. Book a service to track live.')
                                      : (strings.isUrdu
                                          ? 'آپ نے ابھی تک کوئی سروس بک نہیں کی ہے۔'
                                          : 'You haven\'t booked any service yet.'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textGrey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return ListView(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.horizontalPadding(context),
                          vertical: 2,
                        ),
                        children: [
                          for (final req in hiringReqs)
                            _HiringRequestStatusCard(req: req),
                          for (final booking in bookings)
                            BookingCard(
                              booking: booking,
                              onTap: () {
                                if (selectedTab == 1) {
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.clientBookTracking,
                                    arguments: booking.id,
                                  );
                                } else if (booking.isJob) {
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.clientJobDetail,
                                    arguments: booking.id,
                                  );
                                } else if (booking.rawStatus == 'paid') {
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.clientReceipt,
                                    arguments: booking.id,
                                  );
                                } else {
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.clientBookTracking,
                                    arguments: booking.id,
                                  );
                                }
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HiringRequestStatusCard extends StatelessWidget {
  final Map<String, dynamic> req;

  const _HiringRequestStatusCard({required this.req});

  @override
  Widget build(BuildContext context) {
    final status = (req['status'] ?? 'newRequest').toString();
    final number = (req['number'] ?? '').toString();
    final category = (req['categoryName'] ?? 'Household Staff').toString();
    final closeReason = (req['closeReason'] ?? '').toString().trim();

    final hasAssigned = status == 'confirmed' ||
        status == 'assigned' ||
        (req['contractId'] ?? '').toString().trim().isNotEmpty ||
        (req['assignedWorkerId'] ?? '').toString().trim().isNotEmpty;

    String statusLabel;
    Color statusColor;
    if (status == 'closed') {
      statusLabel = closeReason.isNotEmpty ? closeReason : 'Closed';
      statusColor = AppColors.textGrey;
    } else if (hasAssigned) {
      statusLabel = 'Worker Assigned';
      statusColor = AppColors.green;
    } else if (status == 'inProgress') {
      statusLabel = 'Finding a Worker';
      statusColor = AppColors.orange;
    } else {
      statusLabel = 'Request Received';
      statusColor = AppColors.navy;
    }

    final isConfirmed = hasAssigned && status != 'closed';

    return InkWell(
      onTap: isConfirmed
          ? () {
              Navigator.of(context, rootNavigator: true).pushNamed(
                AppRoutes.clientWorkerAssigned,
                arguments: {'requestId': req['id']},
              );
            }
          : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isConfirmed
                ? AppColors.green.withValues(alpha: 0.45)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    number.isNotEmpty ? '$category • $number' : category,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            if (isConfirmed)
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.green,
              ),
          ],
        ),
      ),
    );
  }
}
