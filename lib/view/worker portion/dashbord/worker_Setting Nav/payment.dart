import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/Providers/worker%20profile/setting_provide.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/worker%20Setting/payment.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_Setting%20Nav/payout.dart';

class WorkerEarningsScreen extends ConsumerWidget {
  const WorkerEarningsScreen({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earnings = ref.watch(workerEarningsProvider);
    final strings = ref.watch(appStringsProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    final displayName = strings.isUrdu && earnings.urduWorkerName != null
        ? earnings.urduWorkerName!
        : earnings.workerName;
    final displayProfession = strings.isUrdu && earnings.urduProfession != null
        ? earnings.urduProfession!
        : earnings.profession;
    final displayGrowth = strings.isUrdu && earnings.urduMonthlyGrowth != null
        ? earnings.urduMonthlyGrowth!
        : earnings.monthlyGrowth;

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
                          ),
                          const SizedBox(height: 24),
                          WorkerEarningSummaryCards(
                            monthlyEarning: strings.isUrdu
                                ? '${earnings.monthlyEarning.replaceAll('Rs', '')} روپے'
                                : earnings.monthlyEarning,
                            totalEarning: strings.isUrdu
                                ? '${earnings.totalEarning.replaceAll('Rs', '')} روپے'
                                : earnings.totalEarning,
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
                        data: earnings.monthlyData,
                        growth: displayGrowth,
                      ),

                      const SizedBox(height: 20),

                      WorkerWithdrawButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const WorkerPayoutSetupScreen(),
                            ),
                          );
                        },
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

                      ...earnings.payments.map(
                        (payment) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: WorkerPaymentCard(payment: payment),
                        ),
                      ),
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
