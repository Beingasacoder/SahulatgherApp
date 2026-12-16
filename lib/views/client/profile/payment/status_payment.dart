import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/profile/payment_status_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/profile/profile_provider.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/status_payment.dart';

class _PaymentApprovingNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setApproving(bool value) => state = value;
}

final _paymentApprovingProvider =
    NotifierProvider.autoDispose<_PaymentApprovingNotifier, bool>(
  _PaymentApprovingNotifier.new,
);

class PaymentStatusScreen extends ConsumerStatefulWidget {
  const PaymentStatusScreen({super.key});

  @override
  ConsumerState<PaymentStatusScreen> createState() =>
      _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends ConsumerState<PaymentStatusScreen> {
  @override
  Widget build(BuildContext context) {
    final defaultPayment = ref.watch(paymentStatusProvider);
    final hPad = Responsive.wp(context, 4);
    final isApproving = ref.watch(_paymentApprovingProvider);

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final bookingId = routeArgs is String ? routeArgs.trim() : '';
    final liveBooking = bookingId.isNotEmpty
        ? ref.watch(singleBookingStreamProvider(bookingId)).value
        : null;

    final isCash = liveBooking != null &&
        ((liveBooking.paymentMethod ?? 'cash') == 'cash' ||
            (liveBooking.paymentMethod ?? '').toLowerCase().contains('cash'));
    final rawStatus = liveBooking?.rawStatus ?? '';

    final payment = liveBooking != null
        ? PaymentStatusModel(
            amount: 'Rs ${liveBooking.amount.toInt()}',
            description:
                isCash ? 'Cash on Completion' : 'Escrow Security Payment',
            securityStatus: isCash
                ? 'Pay worker after completion'
                : 'Payment Status: ${liveBooking.paymentStatus}',
            steps: [
              PaymentTimelineModel(
                title: isCash ? 'Cash Payment Selected' : 'Payment Held',
                subtitle: isCash
                    ? 'Pay worker after completion'
                    : (liveBooking.paymentStatus == 'verifying'
                        ? 'Admin verification pending'
                        : 'Escrow secured'),
                trailing: !isCash && liveBooking.paymentStatus != 'unpaid'
                    ? 'Done'
                    : 'Pending',
                state: (!isCash && liveBooking.paymentStatus != 'unpaid')
                    ? PaymentStepState.done
                    : PaymentStepState.current,
              ),
              PaymentTimelineModel(
                title: 'Work in Progress',
                subtitle:
                    rawStatus == 'inProgress' ? 'In Progress' : 'Scheduled',
                trailing: rawStatus == 'inProgress' ? 'Live' : '',
                state: (rawStatus == 'completedByWorker' || rawStatus == 'paid')
                    ? PaymentStepState.done
                    : (rawStatus == 'inProgress'
                        ? PaymentStepState.current
                        : PaymentStepState.pending),
              ),
              PaymentTimelineModel(
                title: 'Work Completed',
                subtitle:
                    rawStatus == 'completedByWorker' || rawStatus == 'paid'
                        ? 'Worker completed'
                        : 'Pending',
                trailing: '',
                state: rawStatus == 'paid'
                    ? PaymentStepState.done
                    : (rawStatus == 'completedByWorker'
                        ? PaymentStepState.current
                        : PaymentStepState.pending),
              ),
              PaymentTimelineModel(
                title: 'Payment Release',
                subtitle:
                    rawStatus == 'paid' ? 'Released' : 'Pending your approval',
                trailing: rawStatus == 'paid' ? 'Paid' : 'Pending',
                state: rawStatus == 'paid'
                    ? PaymentStepState.done
                    : PaymentStepState.pending,
              ),
            ],
          )
        : defaultPayment;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Payment Status',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: Colors.white, fontSize: 18),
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
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EscrowCard(payment: payment),
                        const SizedBox(height: 22),
                        const Text(
                          'Project Lifecycle Timeline',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 18),
                        for (int i = 0; i < payment.steps.length; i++)
                          PaymentTimeline(
                            step: payment.steps[i],
                            isLast: i == payment.steps.length - 1,
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
                  child: Column(
                    children: [
                      if (liveBooking == null ||
                          rawStatus == 'completedByWorker') ...[
                        PaymentActionButton(
                          title: isApproving
                              ? 'Releasing Payment...'
                              : 'Approve & Release Payment',
                          onPressed: isApproving
                              ? () {}
                              : () async {
                                  if (liveBooking == null) {
                                    Navigator.pushNamed(
                                        context, AppRoutes.clientReceipt);
                                    return;
                                  }
                                  final user =
                                      ref.read(firebaseUserProvider).value;
                                  if (user == null) return;
                                  ref
                                      .read(_paymentApprovingProvider.notifier)
                                      .setApproving(true);
                                  try {
                                    await ref
                                        .read(bookingServiceProvider)
                                        .approveAndReleaseTransaction(
                                          bookingId: liveBooking.id,
                                          clientId: user.uid,
                                        );
                                    var alreadyReviewed = false;
                                    try {
                                      final revSnap = await FirebaseFirestore
                                          .instance
                                          .collection('reviews')
                                          .doc(
                                              '${liveBooking.id}_client_to_worker')
                                          .get();
                                      alreadyReviewed = revSnap.exists;
                                    } catch (_) {}
                                    if (!context.mounted) return;
                                    if (alreadyReviewed) {
                                      Navigator.pushReplacementNamed(
                                        context,
                                        AppRoutes.clientReceipt,
                                        arguments: liveBooking.id,
                                      );
                                    } else {
                                      Navigator.pushReplacementNamed(
                                        context,
                                        AppRoutes.clientReview,
                                        arguments: {
                                          'bookingId': liveBooking.id,
                                          'workerId': liveBooking.workerId,
                                          'workerName':
                                              liveBooking.workerName ??
                                                  'Sahulat Worker',
                                          'service': liveBooking.service,
                                          'amount': liveBooking.amount,
                                          'paymentMethod':
                                              liveBooking.paymentMethod ??
                                                  'cash',
                                          'date': liveBooking.date,
                                        },
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(e
                                              .toString()
                                              .replaceFirst('Exception: ', '')),
                                          backgroundColor: Colors.red.shade700,
                                        ),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      ref
                                          .read(_paymentApprovingProvider
                                              .notifier)
                                          .setApproving(false);
                                    }
                                  }
                                },
                        ),
                        const SizedBox(height: 10),
                      ] else if (rawStatus == 'paid') ...[
                        PaymentActionButton(
                          title: 'View Invoice Receipt',
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.clientReceipt,
                              arguments: liveBooking.id,
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                      PaymentActionButton(
                        title: 'Dispute File Karein',
                        isDanger: true,
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.clientComplaint,
                            arguments: liveBooking?.id,
                          );
                        },
                      ),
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
}
