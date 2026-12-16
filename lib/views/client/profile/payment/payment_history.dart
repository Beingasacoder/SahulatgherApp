import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/models/profile/payment_history_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/profile/payment_history_provider.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/payment_history.dart';

final _clientPaymentBookingsProvider = FutureProvider.autoDispose
    .family<List<BookingModel>, int>((ref, tab) async {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return const [];
  final snap = await FirebaseFirestore.instance
      .collection('bookings')
      .where('clientId', isEqualTo: user.uid)
      .limit(50)
      .get();
  var list = snap.docs.map(BookingModel.fromFirestore).toList();
  if (tab == 1) {
    list = list.where((b) => b.rawStatus == 'paid').toList();
  } else if (tab == 2) {
    list = list
        .where((b) =>
            (b.paymentStatus == 'unpaid' || b.paymentStatus == 'verifying') &&
            b.rawStatus != 'cancelled' &&
            b.rawStatus != 'rejected')
        .toList();
  }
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

final _clientContractInvoicesProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, int>((ref, tab) async {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return const [];
  final snap = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('contractInvoices')
      .limit(30)
      .get();
  var list = snap.docs
      .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
      .toList();
  if (tab == 1) {
    list = list.where((i) => i['status'] == 'paid').toList();
  } else if (tab == 2) {
    list = list
        .where((i) =>
            i['status'] == 'due' ||
            i['status'] == 'verifying' ||
            i['status'] == 'failed')
        .toList();
  }
  list.sort((a, b) {
    final aTs = a['issuedAt'] as Timestamp?;
    final bTs = b['issuedAt'] as Timestamp?;
    if (aTs == null && bTs == null) return 0;
    if (aTs == null) return 1;
    if (bTs == null) return -1;
    return bTs.compareTo(aTs);
  });
  return list;
});

class PaymentHistoryScreen extends ConsumerWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(paymentHistoryTabProvider);
    final liveAsync = ref.watch(_clientPaymentBookingsProvider(selectedTab));
    final contractInvAsync =
        ref.watch(_clientContractInvoicesProvider(selectedTab));
    final fallbackList = ref.watch(paymentHistoryListProvider);
    final hPad = Responsive.horizontalPadding(context);

    final liveList = liveAsync.value ?? const <BookingModel>[];
    final contractInvoices =
        contractInvAsync.value ?? const <Map<String, dynamic>>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Payment History',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 12),
                  child: Row(
                    children: [
                      PaymentHistoryTab(
                        title: 'All',
                        isSelected: selectedTab == 0,
                        onTap: () =>
                            ref.read(paymentHistoryTabProvider.notifier).state = 0,
                      ),
                      const SizedBox(width: 8),
                      PaymentHistoryTab(
                        title: 'Paid',
                        isSelected: selectedTab == 1,
                        onTap: () =>
                            ref.read(paymentHistoryTabProvider.notifier).state = 1,
                      ),
                      const SizedBox(width: 8),
                      PaymentHistoryTab(
                        title: 'Pending',
                        isSelected: selectedTab == 2,
                        onTap: () =>
                            ref.read(paymentHistoryTabProvider.notifier).state = 2,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: (liveAsync.isLoading || contractInvAsync.isLoading) &&
                          liveList.isEmpty &&
                          contractInvoices.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : (liveList.isNotEmpty || contractInvoices.isNotEmpty)
                          ? ListView(
                              physics: const BouncingScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 16),
                              children: [
                                for (final inv in contractInvoices) ...[
                                  Builder(
                                    builder: (context) {
                                      final rawStatus =
                                          (inv['status'] ?? 'due').toString();
                                      final dueTs = inv['dueDate'] as Timestamp?;
                                      final isOverdue = rawStatus == 'due' &&
                                          dueTs != null &&
                                          dueTs
                                              .toDate()
                                              .isBefore(DateTime.now());
                                      final displayStatus = rawStatus == 'paid'
                                          ? 'Paid'
                                          : (isOverdue
                                              ? 'Overdue'
                                              : (rawStatus == 'verifying'
                                                  ? 'Verifying'
                                                  : (rawStatus == 'failed'
                                                      ? 'Failed'
                                                      : 'Pending')));
                                      final amount =
                                          (inv['amount'] as num?)?.toInt() ?? 0;
                                      final cardItem = PaymentHistoryItem(
                                        id: inv['id'].toString(),
                                        providerName: (inv['workerName'] ??
                                                    inv['roleTitle'] ??
                                                    'Monthly Staff')
                                                .toString()
                                                .isNotEmpty
                                            ? (inv['workerName'] ??
                                                    inv['roleTitle'] ??
                                                    'Monthly Staff')
                                                .toString()
                                            : 'Monthly Staff',
                                        serviceName:
                                            '${inv['title'] ?? 'Monthly Invoice'} (${inv['number'] ?? ''})',
                                        date: dueTs != null
                                            ? 'Due ${dueTs.toDate().day}/${dueTs.toDate().month}/${dueTs.toDate().year}'
                                            : (inv['month'] ?? '').toString(),
                                        amount: 'Rs $amount',
                                        status: displayStatus,
                                      );
                                      return PaymentHistoryCard(
                                        item: cardItem,
                                        onTap: () {
                                          if (rawStatus == 'due' ||
                                              rawStatus == 'failed') {
                                            Navigator.of(context,
                                                    rootNavigator: true)
                                                .pushNamed(
                                              AppRoutes.clientPayment,
                                              arguments: {
                                                'contractInvoiceId': inv['id'],
                                                'contractInvoiceData': inv,
                                              },
                                            );
                                          } else if (rawStatus == 'paid') {
                                            Navigator.of(context,
                                                    rootNavigator: true)
                                                .pushNamed(
                                              AppRoutes.clientReceipt,
                                              arguments: {
                                                'contractInvoiceId': inv['id'],
                                              },
                                            );
                                          } else {
                                            Navigator.of(context,
                                                    rootNavigator: true)
                                                .pushNamed(
                                              AppRoutes.clientPaymentStatus,
                                            );
                                          }
                                        },
                                        onReceiptTap: () {
                                          Navigator.of(context,
                                                  rootNavigator: true)
                                              .pushNamed(
                                            AppRoutes.clientReceipt,
                                            arguments: {
                                              'contractInvoiceId': inv['id'],
                                            },
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ],
                                for (final b in liveList) ...[
                                  Builder(
                                    builder: (context) {
                                      final isPaid = b.rawStatus == 'paid' ||
                                          b.paymentStatus == 'released';
                                      final cardItem = PaymentHistoryItem(
                                        id: b.id,
                                        providerName:
                                            b.workerName ?? 'Sahulat Worker',
                                        serviceName: b.service,
                                        date: b.date,
                                        amount: 'Rs ${b.amount.toInt()}',
                                        status: isPaid ? 'Paid' : 'Pending',
                                      );
                                      return PaymentHistoryCard(
                                        item: cardItem,
                                        onTap: () {
                                          Navigator.of(context,
                                                  rootNavigator: true)
                                              .pushNamed(
                                            AppRoutes.clientPaymentStatus,
                                            arguments: b.id,
                                          );
                                        },
                                        onReceiptTap: () {
                                          Navigator.of(context,
                                                  rootNavigator: true)
                                              .pushNamed(
                                            AppRoutes.clientReceipt,
                                            arguments: b.id,
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ],
                            )
                          : (fallbackList.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No payment records found.',
                                    style: TextStyle(
                                      color: AppColors.textGrey,
                                      fontSize: 14,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 16),
                                  itemCount: fallbackList.length,
                                  itemBuilder: (context, index) {
                                    final item = fallbackList[index];
                                    return PaymentHistoryCard(
                                      item: item,
                                      onTap: () {
                                        Navigator.of(context, rootNavigator: true)
                                            .pushNamed(
                                                AppRoutes.clientPaymentStatus);
                                      },
                                      onReceiptTap: () {
                                        Navigator.of(context, rootNavigator: true)
                                            .pushNamed(AppRoutes.clientReceipt);
                                      },
                                    );
                                  },
                                )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
