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
      onNavigateToBids!();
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

    final workerName = (worker?.name != null && worker!.name.trim().isNotEmpty)
        ? worker.name.trim()
        : ((userProfile?.name != null && userProfile!.name!.trim().isNotEmpty)
            ? userProfile.name!.trim()
            : (strings.isUrdu ? 'کاریگر' : 'Worker'));

    final content = Container(
      width: double.infinity,
      color: const Color(0xFFF8F9FA),
      child: Column(
        children: [
          WorkerDashboardHeader(
            dashboard: dashboard,
            customWorkerName: workerName,
            profilePicUrl: worker?.profilePicUrl,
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
                    Text(
                      strings.todaysPerformance,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: WorkerDashboardMetricCard(
                            title: strings.todaysEarnings,
                            value: worker != null && worker.dailyRate > 0
                                ? (strings.isUrdu ? 'روپے ${worker.dailyRate.toInt()}' : 'Rs ${worker.dailyRate.toInt()}')
                                : dashboard.totalEarnings,
                            valueColor: AppColors.green,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: WorkerDashboardMetricCard(
                            title: strings.completedJobs,
                            value: worker != null
                                ? '${worker.totalJobs}'
                                : dashboard.completedJobs,
                            valueColor: AppColors.navy,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: WorkerDashboardMetricCard(
                            title: strings.rating,
                            value: worker != null
                                ? '⭐ ${worker.rating > 0 ? worker.rating.toStringAsFixed(1) : "5.0"}'
                                : '⭐ ${dashboard.rating}',
                            valueColor: AppColors.navy,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: WorkerDashboardActionButton(
                            title: strings.viewNewJobs,
                            backgroundColor: AppColors.green,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.workerJobDetails,
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: WorkerDashboardActionButton(
                            title: strings.viewYourBids,
                            backgroundColor: AppColors.splashBackground,
                            onTap: () => _openBids(context),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.newJobsInArea,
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
                          child: Text(
                            strings.viewActiveJobs,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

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
