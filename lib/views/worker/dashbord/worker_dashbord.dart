import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashbord.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_detail.dart';
import 'package:sahulatgher/views/worker/verification/verification_rejected_screen.dart';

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

    final verifState = ref.watch(workerVerificationStateProvider).value ??
        const WorkerVerificationState();
    final completedSlots = ref.watch(completedSlotsCountProvider);
    final isApproved = verifState.isApproved;

    // One-time celebratory dialog when account becomes approved
    ref.listen<AsyncValue<WorkerVerificationState>>(workerVerificationStateProvider,
        (prev, next) async {
      final state = next.value;
      if (state == null) return;
      final user = ref.read(firebaseUserProvider).value;
      if (user == null) return;

      if (state.isApproved) {
        final prefs = await SharedPreferences.getInstance();
        final prefKey = 'has_shown_verification_approved_dialog_${user.uid}';
        final alreadyShown = prefs.getBool(prefKey) ?? false;
        if (!alreadyShown) {
          await prefs.setBool(prefKey, true);
          if (!context.mounted) return;
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              contentPadding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Color(0xFFDCFCE7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_rounded,
                      color: Color(0xFF16A34A),
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.isUrdu ? 'مبارک ہو! تصدیق مکمل ہو گئی' : 'Congratulations! Account Verified',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.isUrdu
                        ? 'آپ کا اکاؤنٹ کامیابی سے تصدیق شدہ ہو گیا ہے۔ اب آپ تمام جابز پر بولیاں لگا سکتے ہیں اور کسٹمرز سے آرڈرز لے سکتے ہیں۔'
                        : 'Your profile has been verified! You can now place bids and accept customer bookings.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        strings.isUrdu ? 'کام شروع کریں' : 'Get Started',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      }
    });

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
                    // Home Verification Banner by State:
                    // draft -> 'Documents upload karein (x/5)'
                    // submitted or inReview -> 'Tasdeeq Jaari Hai'
                    // rejected -> 'Documents radd hue, dobara upload karein' opening Error - Verification Rejected
                    // approved -> no banner
                    if (!isApproved) ...[
                      if (verifState.isRejected)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const WorkerVerificationRejectedScreen(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFECACA), width: 1.4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: Color(0xFFDC2626),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.isUrdu
                                              ? 'دستاویزات مسترد ہو گئیں، دوبارہ اپلوڈ کریں'
                                              : 'Documents radd hue, dobara upload karein',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFB91C1C),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          strings.isUrdu
                                              ? 'ایڈمن کی وجوہات دیکھنے اور درست کاغذات جمع کرنے کے لیے یہاں کلک کریں۔'
                                              : 'Some documents were rejected. Tap to view reason and re-upload.',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF991B1B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Color(0xFFDC2626),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else if (verifState.isSubmittedOrInReview)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.workerVerification,
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFED7AA), width: 1.4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.hourglass_top_rounded,
                                    color: Color(0xFFC2410C),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.isUrdu
                                              ? 'تصدیق جاری ہے (Tasdeeq Jaari Hai)'
                                              : 'Tasdeeq Jaari Hai',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFC2410C),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          strings.isUrdu
                                              ? 'آپ کے کاغذات ایڈمن کے زیر جائزہ ہیں۔ منظور ہوتے ہی بولیاں لگا سکیں گے۔'
                                              : 'Your documents are under review. You can place bids once approved.',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF9A3412),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Color(0xFFC2410C),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        // Draft state: Documents upload karein (x/5)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.workerVerification,
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFDE68A)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.upload_file_rounded,
                                    color: Color(0xFFD97706),
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.isUrdu
                                              ? 'دستاویزات اپلوڈ کریں ($completedSlots/5)'
                                              : 'Documents upload karein ($completedSlots/5)',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF92400E),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          strings.isUrdu
                                              ? 'کام شروع کرنے اور بولیاں لگانے کے لیے اپنی تصدیق مکمل کریں۔ یہاں کلک کریں۔'
                                              : 'Complete your verification to accept jobs and place bids. Tap here.',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFFB45309),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Color(0xFFD97706),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],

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
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WorkerJobDetailsScreen(
                                  jobId: job.id,
                                  isFromDashboard: true,
                                ),
                              ),
                            );
                          },
                          onBidTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WorkerJobDetailsScreen(
                                  jobId: job.id,
                                  isFromDashboard: true,
                                ),
                              ),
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
