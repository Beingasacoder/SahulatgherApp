import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/my_booking.dart';

final _serviceHistoryBookingsProvider =
    FutureProvider.autoDispose<List<BookingModel>>((ref) async {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return const [];
  final snap = await FirebaseFirestore.instance
      .collection('bookings')
      .where('clientId', isEqualTo: user.uid)
      .limit(50)
      .get();
  const historyStatuses = {'paid', 'cancelled', 'rejected', 'noShow'};
  final list = snap.docs
      .map(BookingModel.fromFirestore)
      .where((b) => historyStatuses.contains(b.rawStatus))
      .toList();
  list.sort((a, b) {
    final aTs = a.updatedAt ?? a.createdAt;
    final bTs = b.updatedAt ?? b.createdAt;
    if (aTs == null && bTs == null) return 0;
    if (aTs == null) return 1;
    if (bTs == null) return -1;
    return bTs.compareTo(aTs);
  });
  return list.take(20).toList();
});

final _serviceHistoryContractsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return const [];
  final snap = await FirebaseFirestore.instance
      .collection('contracts')
      .where('partyId', isEqualTo: user.uid)
      .limit(30)
      .get();
  final list =
      snap.docs.map((d) => <String, dynamic>{'id': d.id, ...d.data()}).toList();
  list.sort((a, b) {
    final aTs = a['startDate'] as Timestamp?;
    final bTs = b['startDate'] as Timestamp?;
    if (aTs == null && bTs == null) return 0;
    if (aTs == null) return 1;
    if (bTs == null) return -1;
    return bTs.compareTo(aTs);
  });
  return list;
});

class BusinessBookingsScreen extends ConsumerWidget {
  final VoidCallback? onReceiptTap;
  final VoidCallback? onBookAgainTap;

  const BusinessBookingsScreen({
    super.key,
    this.onReceiptTap,
    this.onBookAgainTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(businessBookingTabProvider);
    final strings = ref.watch(appStringsProvider);
    final historyAsync = ref.watch(_serviceHistoryBookingsProvider);
    final contractsAsync = ref.watch(_serviceHistoryContractsProvider);
    final liveHistory = historyAsync.value ?? const [];
    final liveContracts = contractsAsync.value ?? const <Map<String, dynamic>>[];

    final List<BusinessBooking> mappedLive = liveHistory.map((b) {
      final isPaid = b.rawStatus == 'paid';
      final wName = b.workerName ?? 'Sahulat Worker';
      final parts = wName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      final init = parts.isEmpty
          ? 'SW'
          : (parts.length >= 2
              ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
              : parts[0].substring(0, 1).toUpperCase());
      return BusinessBooking(
        id: b.id,
        workerName: wName,
        service: b.service,
        date: b.date,
        shift: b.time,
        price: 'Rs ${b.amount.toInt()}',
        status: isPaid ? 'Completed' : 'Cancelled',
        initials: init,
      );
    }).toList();

    final allCount = mappedLive.length;
    final completedCount =
        mappedLive.where((b) => b.status == 'Completed').length;
    final cancelledCount =
        mappedLive.where((b) => b.status == 'Cancelled').length;

    final bookings = mappedLive.where((booking) {
      if (selectedTab == 1) return booking.status == 'Completed';
      if (selectedTab == 2) return booking.status == 'Cancelled';
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                _header(context, strings),

                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                      vertical: 12,
                    ),
                    children: [
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          BookingFilterTab(
                            title: '${strings.tabAll} ($allCount)',
                            selected: selectedTab == 0,
                            onTap: () {
                              ref
                                  .read(businessBookingTabProvider.notifier)
                                  .state = 0;
                            },
                          ),
                          BookingFilterTab(
                            title: '${strings.tabCompleted} ($completedCount)',
                            selected: selectedTab == 1,
                            onTap: () {
                              ref
                                  .read(businessBookingTabProvider.notifier)
                                  .state = 1;
                            },
                          ),
                          BookingFilterTab(
                            title: '${strings.tabCancelled} ($cancelledCount)',
                            selected: selectedTab == 2,
                            onTap: () {
                              ref
                                  .read(businessBookingTabProvider.notifier)
                                  .state = 2;
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      if (historyAsync.isLoading && contractsAsync.isLoading)
                        const Padding(
                          padding: EdgeInsets.only(top: 50),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (bookings.isEmpty && liveContracts.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 50),
                          child: Center(
                            child: Text(
                              strings.noBookingsFound,
                              style: const TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                      else ...[
                        for (final c in liveContracts)
                          _MonthlyContractHistoryCard(contract: c),
                        ...bookings.map(
                          (booking) => BusinessBookingCard(
                            booking: booking,
                            onReceiptTap: onReceiptTap ??
                                () {
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.clientReceipt,
                                    arguments: booking.id,
                                  );
                                },
                            onBookAgainTap: onBookAgainTap ??
                                () {
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.clientElectrician,
                                    arguments: booking.service,
                                  );
                                },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppStrings strings) {
    return Container(
      height: 48,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back,
              size: 19,
              color: AppColors.navy,
            ),
          ),
          Expanded(
            child: Text(
              strings.myBookings,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ),
          const Icon(
            Icons.more_horiz,
            color: AppColors.navy,
          ),
        ],
      ),
    );
  }
}

final _contractReviewedProvider =
    StreamProvider.autoDispose.family<bool, String>((ref, contractId) {
  final id = contractId.trim();
  if (id.isEmpty) return Stream.value(false);
  return FirebaseFirestore.instance
      .collection('reviews')
      .doc('${id}_client_to_worker')
      .snapshots()
      .map((snap) => snap.exists);
});

class _MonthlyContractHistoryCard extends ConsumerWidget {
  final Map<String, dynamic> contract;

  const _MonthlyContractHistoryCard({required this.contract});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = (contract['status'] ?? 'active').toString().toLowerCase();
    final isEnded = status == 'ended';
    final workerName =
        (contract['workerName'] ?? 'Monthly Staff').toString().trim();
    final roleTitle = (contract['roleTitle'] ?? 'Staff').toString().trim();
    final monthlyAmount = (contract['monthlyAmount'] as num?)?.toInt() ?? 0;
    final startTs = contract['startDate'] as Timestamp?;
    final startDt = startTs?.toDate();
    final startStr = startDt != null
        ? '${startDt.day.toString().padLeft(2, '0')}/${startDt.month.toString().padLeft(2, '0')}/${startDt.year}'
        : '-';
    final contractId = (contract['id'] ?? '').toString();
    final alreadyRated =
        ref.watch(_contractReviewedProvider(contractId)).valueOrNull ?? false;
    final canRate = !alreadyRated &&
        (isEnded ||
            (startDt != null &&
                DateTime.now().difference(startDt).inDays >= 30));

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Monthly Booking',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.orange,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isEnded
                      ? Colors.grey.shade200
                      : AppColors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isEnded ? 'Ended' : 'Active',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isEnded ? AppColors.textGrey : AppColors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$workerName • $roleTitle',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Rs $monthlyAmount / mo • Start: $startStr',
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          if (canRate) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pushNamed(
                    AppRoutes.clientReview,
                    arguments: {
                      'contractId': contract['id'],
                      'workerId': (contract['workerId'] ?? '').toString(),
                      'workerName': workerName,
                      'service': roleTitle,
                    },
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.navy,
                  side: const BorderSide(color: AppColors.navy),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                ),
                child: const Text('Rate'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}