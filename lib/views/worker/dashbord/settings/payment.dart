import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker_profile/setting_provide.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/settings/payment.dart';
import 'package:sahulatgher/views/worker/dashbord/settings/payout.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';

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
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final userProfile = ref.watch(currentUserProfileProvider).value;

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    final workerName = worker?.name.trim();
    final profileName = userProfile?.name?.trim();
    final urduWorkerName = earnings.urduWorkerName?.trim();
    final displayName = (workerName != null && workerName.isNotEmpty)
        ? workerName
        : ((profileName != null && profileName.isNotEmpty)
            ? profileName
            : (strings.isUrdu &&
                    urduWorkerName != null &&
                    urduWorkerName.isNotEmpty
                ? urduWorkerName
                : earnings.workerName));

    final workerProf = worker?.profession.trim();
    final urduProf = earnings.urduProfession?.trim();
    final displayProfession = (workerProf != null && workerProf.isNotEmpty)
        ? workerProf
        : (strings.isUrdu && urduProf != null && urduProf.isNotEmpty
            ? urduProf
            : earnings.profession);

    final urduGrowth = earnings.urduMonthlyGrowth?.trim();
    final displayGrowth =
        strings.isUrdu && urduGrowth != null && urduGrowth.isNotEmpty
            ? urduGrowth
            : earnings.monthlyGrowth;

    final verifState = ref.watch(workerVerificationStateProvider).value;
    final verifStatus =
        verifState?.status ?? worker?.verificationStatus ?? 'unverified';
    final isWorkerVerified = verifState?.isApproved == true ||
        worker?.isVerified == true ||
        verifStatus.toLowerCase() == 'approved' ||
        verifStatus.toLowerCase() == 'verified';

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
                            verificationStatus: verifStatus,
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
