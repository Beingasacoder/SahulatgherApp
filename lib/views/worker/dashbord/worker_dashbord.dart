import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashbord.dart';

class WorkerDashboardScreen extends ConsumerWidget {
  final VoidCallback? onNavigateToBids;
  final bool isStandalone;

  const WorkerDashboardScreen({
    super.key,
    this.onNavigateToBids,
    this.isStandalone = false,
  });

  void _openBids(BuildContext context) {
    if (onNavigateToBids != null) {
      onNavigateToBids?.call();
    } else {
      Navigator.pushNamed(
        context,
        AppRoutes.workerBids,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(workerDashboardProvider);
    final jobs = ref.watch(workerDashboardJobsProvider);
    final isOnline = ref.watch(workerOnlineProvider);
    final strings = ref.watch(appStringsProvider);
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final userProfile = ref.watch(currentUserProfileProvider).value;

    final profileName = userProfile?.name?.trim();
    final workerProfileName = worker?.name.trim();

    final workerName =
        (workerProfileName != null && workerProfileName.isNotEmpty)
            ? workerProfileName
            : (profileName != null && profileName.isNotEmpty
                ? profileName
                : (strings.isUrdu ? 'محمد آصف' : 'Muhammad Asif'));

    final workerProfession = worker?.profession.trim();
    final hasWorkerProf =
        workerProfession != null && workerProfession.isNotEmpty;
    final jobsNearYouTitle = strings.isUrdu
        ? 'آپ کے علاقے میں نئی جابز'
        : (hasWorkerProf
            ? '$workerProfession jobs near you'
            : 'Electrician jobs near you');

    final earningsText = (worker != null && worker.dailyRate > 0)
        ? (strings.isUrdu
            ? 'روپے ${worker.dailyRate.toInt()}'
            : 'Rs ${worker.dailyRate.toInt()}')
        : 'Rs 2,400';

    final completedJobsText = (worker != null)
        ? '${worker.totalJobs} ${strings.isUrdu ? "آج" : "Today"}'
        : (strings.isUrdu ? '3 آج' : '3 Today');

    final ratingText = (worker != null)
        ? '⭐ ${worker.rating > 0 ? worker.rating.toStringAsFixed(1) : "4.9"}'
        : '⭐ 4.9';

    final content = Container(
      width: double.infinity,
      color: const Color(0xFFF8F9FA),
      child: Column(
        children: [
          // Header with worker info, status bar & switch
          WorkerDashboardHeader(
            dashboard: dashboard,
            customWorkerName: workerName,
            profilePicUrl: worker?.profilePicUrl ?? userProfile?.photoUrl,
            isOnline: isOnline,
            onOnlineChanged: (value) {
              ref.read(workerOnlineProvider.notifier).toggleOnline(value);
            },
            onNotificationTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.workerNotifications,
              );
            },
            onProfileTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.workerProfile,
              );
            },
            onAvailabilityTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.workerAvailability,
              );
            },
          ),

          // Main Scrollable Body
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: Responsive.contentMaxWidth(context),
                ),
                child: ListView(
                  padding: EdgeInsets.all(
                    Responsive.horizontalPadding(context),
                  ),
                  children: [
                    // Section 1: Today's Performance
                    Text(
                      strings.isUrdu ? 'آج کی کارکردگی' : "Today's Performance",
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 3 Metric Cards Row
                    Row(
                      children: [
                        Expanded(
                          child: WorkerDashboardMetricCard(
                            title: strings.isUrdu
                                ? 'آج کی کمائی'
                                : "Today's Earnings",
                            value: earningsText,
                            valueColor: AppColors.green,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: WorkerDashboardMetricCard(
                            title: strings.isUrdu ? 'مکمل کام' : 'Completed',
                            value: completedJobsText,
                            valueColor: AppColors.navy,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: WorkerDashboardMetricCard(
                            title: strings.isUrdu ? 'ریٹنگ' : 'Rating',
                            value: ratingText,
                            valueColor: AppColors.navy,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Section 2: Action Buttons (View New Jobs & View My Bids)
                    Row(
                      children: [
                        Expanded(
                          child: WorkerDashboardActionButton(
                            title: strings.isUrdu
                                ? 'نئی جابز دیکھیں'
                                : 'View New Jobs',
                            backgroundColor: AppColors.green,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.workerActiveJobs,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: WorkerDashboardActionButton(
                            title: strings.isUrdu
                                ? 'اپنی بڈز دیکھیں'
                                : 'View My Bids',
                            backgroundColor: AppColors.splashBackground,
                            onTap: () => _openBids(context),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Section 3: Jobs Near You Header + View All
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            jobsNearYouTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.workerActiveJobs,
                            );
                          },
                          borderRadius: BorderRadius.circular(4),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            child: Text(
                              strings.isUrdu ? 'ساری دیکھیں' : 'View All',
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.orange,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Section 4: Jobs Cards List
                    ...jobs.map(
                      (job) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: WorkerDashboardJobCard(
                          job: job,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.workerJobDetails,
                            );
                          },
                          onBidTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.workerSubmitBid,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: isStandalone
          ? Scaffold(backgroundColor: const Color(0xFFF8F9FA), body: content)
          : content,
    );
  }
}
