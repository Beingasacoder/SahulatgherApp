import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/wallet_repository.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/models/firebase/wallet_model.dart';
import 'package:sahulatgher/models/worker/worker_profile/worker_payment.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/settings/payment.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/payout.dart';

final _workerSalaryPaymentsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = ref.watch(firebaseUserProvider).value;
  if (user == null) return const [];
  final snap = await FirebaseFirestore.instance
      .collection('payments')
      .where('workerId', isEqualTo: user.uid)
      .where('status', isEqualTo: 'released')
      .limit(30)
      .get();
  return snap.docs
      .map((d) => <String, dynamic>{'id': d.id, ...d.data()})
      .where((p) => (p['bookingId'] ?? '').toString().trim().isEmpty)
      .toList();
});

class WorkerEarningsScreen extends ConsumerStatefulWidget {
  const WorkerEarningsScreen({super.key});

  @override
  ConsumerState<WorkerEarningsScreen> createState() =>
      _WorkerEarningsScreenState();
}

class _WorkerEarningsScreenState extends ConsumerState<WorkerEarningsScreen> {
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatPKR(int amount, bool isUrdu) {
    final formatted = amount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return isUrdu ? '$formatted روپے' : 'Rs $formatted';
  }

  List<WorkerEarningMonth> _buildMonthlyChartData(Map<String, int> monthly) {
    final now = DateTime.now();
    final List<WorkerEarningMonth> items = [];
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    for (int i = 5; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final key = '${d.year}${d.month.toString().padLeft(2, '0')}';
      final amount = (monthly[key] ?? 0).toDouble();
      final label = amount >= 1000
          ? '${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}k'
          : '${amount.toInt()}';
      items.add(
        WorkerEarningMonth(
          month: monthNames[d.month - 1],
          amount: amount,
          label: label,
        ),
      );
    }
    return items;
  }

  Future<void> _handleWithdraw(
    WalletModel wallet,
    AppStrings strings,
  ) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    final isUrdu = strings.isUrdu;

    // 1. Check if worker has set up a payout account in workers/{uid}/private/payout
    final payoutData =
        await ref.read(workerServiceProvider).getPayoutDetails(user.uid);

    final preferred = (payoutData?['preferred'] as String?)?.toLowerCase();
    String accountNum = '';
    String methodName = '';

    if (preferred == 'easypaisa') {
      accountNum =
          (payoutData?['easypaisa'] as Map?)?['number'] as String? ?? '';
      methodName = 'Easypaisa';
    } else if (preferred == 'bank') {
      accountNum = (payoutData?['bank'] as Map?)?['iban'] as String? ?? '';
      methodName = 'Bank Transfer';
    } else if (preferred == 'jazzcash') {
      accountNum =
          (payoutData?['jazzcash'] as Map?)?['number'] as String? ?? '';
      methodName = 'JazzCash';
    }

    if (!mounted) return;

    if (accountNum.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title:
              Text(isUrdu ? 'رقم وصولی کا کھاتہ' : 'Payout Account Required'),
          content: Text(
            isUrdu
                ? 'رقم نکلوانے کے لیے پہلے اپنا JazzCash، Easypaisa یا Bank اکاؤنٹ درج کریں۔'
                : 'Please configure your JazzCash, Easypaisa, or Bank account before requesting a withdrawal.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(isUrdu ? 'منسوخ' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WorkerPayoutSetupScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
              ),
              child: Text(isUrdu ? 'کھاتہ شامل کریں' : 'Set Up Account'),
            ),
          ],
        ),
      );
      return;
    }

    // 2. Minimum withdrawal threshold check (Rs 500)
    final minWithdraw =
        await ref.read(walletRepositoryProvider).getMinWithdraw();
    if (!mounted) return;

    if (wallet.available < minWithdraw) {
      _showMessage(
        context,
        isUrdu
            ? 'کم از کم رقم نکالنے کی حد $minWithdraw روپے ہے۔ آپ کا دستیاب بیلنس ${_formatPKR(wallet.available, isUrdu)} ہے۔'
            : 'Minimum withdrawal amount is Rs $minWithdraw. Your available balance is ${_formatPKR(wallet.available, false)}.',
      );
      return;
    }

    // Mask account number
    final cleanNum = accountNum.replaceAll(' ', '');
    final masked = cleanNum.length > 6
        ? '${cleanNum.substring(0, 4)}****${cleanNum.substring(cleanNum.length - 3)}'
        : cleanNum;

    // 3. Show Withdrawal Dialog / Bottom Sheet
    final amountController =
        TextEditingController(text: wallet.available.toString());
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isUrdu ? 'رقم نکلوانے کی درخواست' : 'Request Withdrawal',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isUrdu
                        ? 'آپ کی رقم آپ کے منتخب کردہ کھاتے میں منتقل کر دی جائے گی۔'
                        : 'Your funds will be transferred to your registered account.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Account Details Summary
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_rounded,
                          color: AppColors.green,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                methodName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppColors.navy,
                                ),
                              ),
                              Text(
                                masked,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _formatPKR(wallet.available, isUrdu),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    isUrdu ? 'رقم (روپوں میں)' : 'Amount (PKR)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: 'Rs ',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      hintText: '500',
                    ),
                  ),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final entered = int.tryParse(
                                amountController.text.trim(),
                              );
                              if (entered == null || entered < minWithdraw) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isUrdu
                                          ? 'کم از کم رقم $minWithdraw روپے ہونی چاہیے۔'
                                          : 'Minimum withdrawal amount is Rs $minWithdraw.',
                                    ),
                                    backgroundColor: Colors.red.shade700,
                                  ),
                                );
                                return;
                              }
                              if (entered > wallet.available) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isUrdu
                                          ? 'رقم دستیاب بیلنس سے زیادہ نہیں ہو سکتی۔'
                                          : 'Amount exceeds available balance.',
                                    ),
                                    backgroundColor: Colors.red.shade700,
                                  ),
                                );
                                return;
                              }

                              setSheetState(() => isSubmitting = true);
                              try {
                                await ref
                                    .read(walletRepositoryProvider)
                                    .requestWithdrawal(
                                      uid: user.uid,
                                      amount: entered,
                                      method: methodName.toLowerCase(),
                                      accountMasked: masked,
                                      minWithdraw: minWithdraw,
                                    );

                                if (ctx.mounted) Navigator.pop(ctx);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isUrdu
                                            ? 'رقم نکلوانے کی درخواست کامیابی سے جمع ہو گئی ہے۔'
                                            : 'Withdrawal request submitted successfully.',
                                      ),
                                      backgroundColor: AppColors.green,
                                    ),
                                  );
                                }
                              } catch (e) {
                                setSheetState(() => isSubmitting = false);
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.toString()),
                                      backgroundColor: Colors.red.shade700,
                                    ),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isUrdu ? 'درخواست جمع کروائیں' : 'Submit Request',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final userProfile = ref.watch(currentUserProfileProvider).value;
    final walletAsync = ref.watch(workerWalletStreamProvider);
    final payoutsAsync = ref.watch(workerPayoutsStreamProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    final workerName = worker?.name.trim();
    final profileName = userProfile?.name?.trim();
    final displayName = (workerName != null && workerName.isNotEmpty)
        ? workerName
        : ((profileName != null && profileName.isNotEmpty)
            ? profileName
            : (strings.isUrdu ? 'کارکن' : 'Worker'));

    final displayProfession = worker?.profession.isNotEmpty == true
        ? worker!.profession
        : (strings.isUrdu ? 'ماہر کاریگر' : 'Professional');

    final verifState = ref.watch(workerVerificationStateProvider).value;
    final verifStatus =
        verifState?.status ?? worker?.verificationStatus ?? 'unverified';
    final isSuspended = isAccountSuspended(
      userStatus: userProfile?.status,
      workerStatus: worker?.status,
    );
    final isWorkerVerified = !isSuspended &&
        (verifState?.isApproved == true ||
            worker?.isVerified == true ||
            verifStatus.toLowerCase() == 'approved' ||
            verifStatus.toLowerCase() == 'verified');

    final now = DateTime.now();
    final currentMonthKey =
        '${now.year}${now.month.toString().padLeft(2, '0')}';

    final wallet =
        walletAsync.value ?? WalletModel(uid: userProfile?.uid ?? '');
    final bookings =
        ref.watch(workerBookingsProvider).value ?? const <BookingModel>[];
    final salaryPayments = ref.watch(_workerSalaryPaymentsProvider).value ??
        const <Map<String, dynamic>>[];
    int bookingsTotalEarned = 0;
    final Map<String, int> bookingsMonthly = {};
    final List<BookingModel> completedBookings = [];
    for (final b in bookings) {
      final isDone = b.rawStatus == 'completedByWorker' ||
          b.rawStatus == 'approved' ||
          b.rawStatus == 'paid' ||
          b.status == BookingStatus.completed;
      if (!isDone) continue;
      final amt = b.amount.toInt();
      if (amt <= 0) continue;
      completedBookings.add(b);
      bookingsTotalEarned += amt;
      final dt = (b.updatedAt ?? b.createdAt)?.toDate() ?? now;
      final mKey = '${dt.year}${dt.month.toString().padLeft(2, '0')}';
      bookingsMonthly[mKey] = (bookingsMonthly[mKey] ?? 0) + amt;
    }

    for (final sp in salaryPayments) {
      final gross = (sp['amount'] as num?)?.toInt() ?? 0;
      final comm = (sp['commission'] as num?)?.toInt() ??
          (sp['commissionAmount'] as num?)?.toInt() ??
          0;
      final netAmt = (sp['netAmount'] as num?)?.toInt() ?? (gross - comm);
      if (netAmt <= 0) continue;
      bookingsTotalEarned += netAmt;
      final dt = ((sp['releasedAt'] ?? sp['updatedAt'] ?? sp['createdAt'])
                  as Timestamp?)
              ?.toDate() ??
          now;
      final mKey = '${dt.year}${dt.month.toString().padLeft(2, '0')}';
      bookingsMonthly[mKey] = (bookingsMonthly[mKey] ?? 0) + netAmt;
    }

    final mergedMonthly = <String, int>{...wallet.monthly};
    for (final entry in bookingsMonthly.entries) {
      final existingVal = mergedMonthly[entry.key] ?? 0;
      if (entry.value > existingVal) {
        mergedMonthly[entry.key] = entry.value;
      }
    }

    final monthlyChartData = _buildMonthlyChartData(mergedMonthly);

    // Format current month earnings and total earnings
    final currentMonthEarned = mergedMonthly[currentMonthKey] ?? 0;
    final totalEarnedAmount = wallet.totalEarned > bookingsTotalEarned
        ? wallet.totalEarned
        : bookingsTotalEarned;
    final formattedMonthly = _formatPKR(currentMonthEarned, strings.isUrdu);
    final formattedTotal = _formatPKR(totalEarnedAmount, strings.isUrdu);
    final formattedAvailable = _formatPKR(wallet.available, strings.isUrdu);
    final formattedPending = _formatPKR(wallet.pending, strings.isUrdu);

    final payouts = payoutsAsync.value ?? [];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.splashBackground,
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        12,
                        horizontalPadding,
                        18,
                      ),
                      child: Column(
                        children: [
                          WorkerEarningsProfile(
                            name: displayName,
                            profession: displayProfession,
                            profilePicUrl:
                                worker?.profilePicUrl ?? userProfile?.photoUrl,
                            verificationStatus:
                                isSuspended ? 'suspended' : verifStatus,
                            isVerified: isWorkerVerified,
                            onAvatarTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.workerProfile,
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          WorkerEarningSummaryCards(
                            monthlyEarning: formattedMonthly,
                            totalEarning: formattedTotal,
                            availableBalance: formattedAvailable,
                            pendingBalance: formattedPending,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Earnings Content
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 16,
                    ),
                    children: [
                      WorkerMonthlyEarningsChart(
                        data: monthlyChartData,
                        growth: strings.isUrdu
                            ? 'رواں ماہ: $formattedMonthly'
                            : 'This Month: $formattedMonthly',
                      ),
                      const SizedBox(height: 20),
                      WorkerWithdrawButton(
                        onPressed: () => _handleWithdraw(
                          wallet,
                          strings,
                        ),
                      ),
                      const SizedBox(height: 20),
                      WorkerRecentPaymentsHeader(
                        onSeeAll: () {
                          _showMessage(
                            context,
                            strings.paymentHistorySoon,
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      if (payouts.isEmpty &&
                          completedBookings.isEmpty &&
                          salaryPayments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 44,
                                  color: Color(0xFFCBD5E1),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  strings.isUrdu
                                      ? 'ابھی تک کوئی ٹرانزیکشن نہیں ہوئی'
                                      : 'No transaction history yet',
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else ...[
                        ...salaryPayments.map((sp) {
                          const months = [
                            'Jan',
                            'Feb',
                            'Mar',
                            'Apr',
                            'May',
                            'Jun',
                            'Jul',
                            'Aug',
                            'Sep',
                            'Oct',
                            'Nov',
                            'Dec'
                          ];
                          final dt = ((sp['releasedAt'] ??
                                      sp['updatedAt'] ??
                                      sp['createdAt']) as Timestamp?)
                                  ?.toDate() ??
                              now;
                          final monLabel = '${months[dt.month - 1]} ${dt.year}';
                          final gross = (sp['amount'] as num?)?.toInt() ?? 0;
                          final comm = (sp['commission'] as num?)?.toInt() ??
                              (sp['commissionAmount'] as num?)?.toInt() ??
                              0;
                          final netAmt = (sp['netAmount'] as num?)?.toInt() ??
                              (gross - comm);
                          final statusStr =
                              strings.isUrdu ? 'موصول شدہ' : 'Released';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: WorkerPaymentCard(
                              payment: WorkerPaymentModel(
                                title: 'Monthly Salary - $monLabel',
                                urduTitle: 'ماہانہ تنخواہ - $monLabel',
                                date: '${dt.day}/${dt.month}/${dt.year}',
                                amount: _formatPKR(netAmt, strings.isUrdu),
                                status: statusStr,
                                urduStatus: statusStr,
                              ),
                            ),
                          );
                        }),
                        ...completedBookings.take(10).map((b) {
                          final dt = (b.updatedAt ?? b.createdAt)?.toDate();
                          final dateStr = dt != null
                              ? '${dt.day}/${dt.month}/${dt.year}'
                              : 'Recent';
                          final isPaid = b.rawStatus == 'approved' ||
                              b.rawStatus == 'paid';
                          final statusStr = isPaid
                              ? (strings.isUrdu ? 'موصول شدہ' : 'Earned')
                              : (strings.isUrdu ? 'مکمل شدہ' : 'Completed');
                          final titleText = b.serviceTitle.isNotEmpty
                              ? b.serviceTitle
                              : (b.service.isNotEmpty ? b.service : 'Job');
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: WorkerPaymentCard(
                              payment: WorkerPaymentModel(
                                title: titleText,
                                urduTitle: titleText,
                                date: dateStr,
                                amount: _formatPKR(
                                    b.amount.toInt(), strings.isUrdu),
                                status: statusStr,
                                urduStatus: statusStr,
                              ),
                            ),
                          );
                        }),
                        ...payouts.map(
                          (payout) {
                            final reqDate = payout.requestedAt?.toDate();
                            final dateStr = reqDate != null
                                ? '${reqDate.day}/${reqDate.month}/${reqDate.year}'
                                : 'Recent';
                            final statusStr = payout.status == 'paid'
                                ? (strings.isUrdu ? 'ادا شدہ' : 'Paid')
                                : (payout.status == 'failed'
                                    ? (strings.isUrdu ? 'ناکام' : 'Failed')
                                    : (strings.isUrdu
                                        ? 'زیرِ جائزہ'
                                        : 'Processing'));

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 9),
                              child: WorkerPaymentCard(
                                payment: WorkerPaymentModel(
                                  title:
                                      '${strings.isUrdu ? "رقم نکلوانے کی درخواست" : "Withdrawal"} (${payout.method.toUpperCase()})',
                                  urduTitle:
                                      'رقم نکلوانے کی درخواست (${payout.method.toUpperCase()})',
                                  date: dateStr,
                                  amount:
                                      _formatPKR(payout.amount, strings.isUrdu),
                                  status: statusStr,
                                  urduStatus: statusStr,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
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
