import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/chat_service.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/models/firebase/platform_settings_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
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
    final isSuspended = isAccountSuspended(
      userStatus: userProfile?.status,
      workerStatus: worker?.status,
    );

    final profileName = userProfile?.name?.trim();
    final workerProfileName = worker?.name.trim();

    final workerName =
        (workerProfileName != null && workerProfileName.isNotEmpty)
            ? workerProfileName
            : (profileName != null && profileName.isNotEmpty
                ? profileName
                : (strings.isUrdu ? 'کاریگر' : 'Worker'));

    final workerProfession = worker?.profession.trim();
    final hasWorkerProf =
        workerProfession != null && workerProfession.isNotEmpty;
    final jobsNearYouTitle = strings.isUrdu
        ? 'آپ کے علاقے میں نئی جابز'
        : (hasWorkerProf
            ? '$workerProfession jobs near you'
            : 'Electrician jobs near you');

    final bookings = ref.watch(workerBookingsProvider).value ?? [];
    final now = DateTime.now();
    final todayCompletedBookings = bookings.where((b) {
      final isDone = b.rawStatus == 'completedByWorker' ||
          b.rawStatus == 'approved' ||
          b.rawStatus == 'paid' ||
          b.status == BookingStatus.completed;
      if (!isDone) return false;
      final dt = (b.updatedAt ?? b.createdAt)?.toDate();
      if (dt == null) return false;
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }).toList();

    final todayEarningsSum = todayCompletedBookings.fold<double>(
      0,
      (sum, b) => sum + b.amount,
    );

    final earningsText = strings.isUrdu
        ? 'روپے ${todayEarningsSum.toInt()}'
        : 'Rs ${todayEarningsSum.toInt()}';

    final completedTodayCount = todayCompletedBookings.length;
    final totalCompletedJobs = worker?.totalJobs ?? 0;
    final completedJobsText = completedTodayCount > 0
        ? '$completedTodayCount ${strings.isUrdu ? "آج" : "Today"}'
        : '$totalCompletedJobs ${strings.isUrdu ? "مکمل" : "Completed"}';

    final ratingText = (worker != null && worker.rating > 0)
        ? '⭐ ${worker.rating.toStringAsFixed(1)}'
        : (strings.isUrdu ? 'نئی پروفائل' : 'New (0.0)');

    final verifState = ref.watch(workerVerificationStateProvider).value ??
        const WorkerVerificationState();
    final completedSlots = ref.watch(completedSlotsCountProvider);
    final isApproved = verifState.isApproved;

    // One-time celebratory dialog when account becomes approved
    ref.listen<AsyncValue<WorkerVerificationState>>(
        workerVerificationStateProvider, (prev, next) async {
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
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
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
                    strings.isUrdu
                        ? 'مبارک ہو! تصدیق مکمل ہو گئی'
                        : 'Congratulations! Account Verified',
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
            isOnline: isSuspended ? false : isOnline,
            onOnlineChanged: (value) {
              if (isSuspended) return;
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
                    if (isSuspended) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFFCA5A5), width: 1.5),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.block_rounded,
                              color: Color(0xFFB91C1C),
                              size: 26,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    strings.isUrdu
                                        ? 'اکاؤنٹ مستقل طور پر معطل ہے'
                                        : 'Account Permanently Suspended',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF991B1B),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    strings.isUrdu
                                        ? 'آپ کا اکاؤنٹ معطل کر دیا گیا ہے۔ آپ تصاویر اپلوڈ یا تصدیق نہیں کر سکتے۔'
                                        : 'Your account is suspended. Image uploads and verification are disabled.',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7F1D1D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (!isApproved) ...[
                      if (verifState.isRejected)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const WorkerVerificationRejectedScreen(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFFFECACA), width: 1.4),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.isUrdu
                                              ? 'دستاویزات مسترد ہو گئیں، دوبارہ اپلوڈ کریں'
                                              : 'Documents rejected, please re-upload',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFB91C1C),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          (verifState.rejectReason != null &&
                                                  verifState.rejectReason!
                                                      .trim()
                                                      .isNotEmpty)
                                              ? verifState.rejectReason!.trim()
                                              : (strings.isUrdu
                                                  ? 'ایڈمن کی وجوہات دیکھنے اور درست کاغذات جمع کرنے کے لیے یہاں کلک کریں۔'
                                                  : 'Some documents were rejected. Tap to view reason and re-upload.'),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFFFED7AA), width: 1.4),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.isUrdu
                                              ? 'تصدیق جاری ہے'
                                              : 'Verification Under Review',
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFFDE68A)),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.isUrdu
                                              ? 'دستاویزات اپلوڈ کریں ($completedSlots/${(worker?.type == 'unskilled' || isHouseholdCategory(worker?.primaryCategoryId ?? '')) ? 4 : 5})'
                                              : 'Upload documents ($completedSlots/${(worker?.type == 'unskilled' || isHouseholdCategory(worker?.primaryCategoryId ?? '')) ? 4 : 5})',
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

                    if (worker?.employedBy != null &&
                        worker!.employedBy!.isNotEmpty) ...[
                      _ActiveEmploymentCard(
                        workerUid: worker.uid,
                        businessId: worker.employedBy!,
                        contractId: worker.contractId,
                        isUrdu: strings.isUrdu,
                        noticeDays: (ref
                                    .watch(platformSettingsProvider)
                                    .value ??
                                const PlatformSettingsModel())
                            .unskilled
                            .noticeDays,
                      ),
                      const SizedBox(height: 16),
                    ] else if (worker != null &&
                        (worker.isVerified ||
                            worker.verificationStatus == 'approved') &&
                        !isOnline) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.green.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.wifi_tethering_rounded,
                                color: AppColors.green, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                strings.isUrdu
                                    ? 'آپ ابھی آف لائن ہیں۔ نئی جابز حاصل کرنے کے لیے آن لائن ہوں۔'
                                    : 'You are Offline. Switch Online to receive new jobs.',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () async {
                                await ref
                                    .read(workerServiceProvider)
                                    .toggleOnlineStatus(worker.uid, true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                              ),
                              child: Text(
                                strings.isUrdu ? 'آن لائن ہوں' : 'Go Online',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Section 1: Today's Performance
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.isUrdu
                              ? 'آج کی کارکردگی'
                              : "Today's Performance",
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.workerMeriActiveJobs,
                            );
                          },
                          icon: const Icon(Icons.work_history_outlined, size: 17),
                          label: Text(
                            strings.isUrdu
                                ? 'میری فعال جابز'
                                : 'My Active Jobs',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.green,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                        ),
                      ],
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
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.workerReviews,
                              );
                            },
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

                    if (worker?.employedBy != null &&
                        worker!.employedBy!.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.orange.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: AppColors.orange, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                strings.isUrdu
                                    ? 'آپ ابھی کام پر ہیں (نئی بولی لگانا بند ہے)'
                                    : 'Aap abhi kaam par hain — Submit Bid is disabled while employed.',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Section 4: Jobs Cards List
                    if (jobs.isEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 8, bottom: 20),
                        padding: const EdgeInsets.symmetric(
                            vertical: 36, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.work_outline_rounded,
                              size: 46,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              strings.isUrdu
                                  ? 'اس وقت کوئی نئی جابز دستیاب نہیں ہیں'
                                  : 'No jobs nearby right now',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.isUrdu
                                  ? 'نئی جابز آتے ہی یہاں ظاہر ہوں گی'
                                  : 'Check back soon for new customer requests',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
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

class _EmploymentCardUiState {
  final bool hasEndRequest;
  final String? todayStatus;
  final String? checkIn;
  final String? checkOut;
  final bool loading;
  final bool marking;
  final bool submittingEnd;

  const _EmploymentCardUiState({
    this.hasEndRequest = false,
    this.todayStatus,
    this.checkIn,
    this.checkOut,
    this.loading = true,
    this.marking = false,
    this.submittingEnd = false,
  });

  _EmploymentCardUiState copyWith({
    bool? hasEndRequest,
    String? todayStatus,
    String? checkIn,
    String? checkOut,
    bool? loading,
    bool? marking,
    bool? submittingEnd,
  }) {
    return _EmploymentCardUiState(
      hasEndRequest: hasEndRequest ?? this.hasEndRequest,
      todayStatus: todayStatus ?? this.todayStatus,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      loading: loading ?? this.loading,
      marking: marking ?? this.marking,
      submittingEnd: submittingEnd ?? this.submittingEnd,
    );
  }
}

class _EmploymentCardNotifier
    extends AutoDisposeFamilyNotifier<_EmploymentCardUiState, String> {
  @override
  _EmploymentCardUiState build(String arg) => const _EmploymentCardUiState();

  void setLoaded({
    bool? hasEndRequest,
    String? todayStatus,
    String? checkIn,
    String? checkOut,
  }) =>
      state = state.copyWith(
        hasEndRequest: hasEndRequest,
        todayStatus: todayStatus,
        checkIn: checkIn,
        checkOut: checkOut,
        loading: false,
      );

  void setLoading(bool value) => state = state.copyWith(loading: value);
  void setSubmittingEnd(bool value) =>
      state = state.copyWith(submittingEnd: value);
  void setHasEndRequest(bool value) =>
      state = state.copyWith(hasEndRequest: value);
  void setMarking(bool value) => state = state.copyWith(marking: value);
  void setCheckIn({required String status, required String time}) =>
      state = state.copyWith(todayStatus: status, checkIn: time);
  void setCheckOut(String time) => state = state.copyWith(checkOut: time);
}

final _employmentCardUiProvider = NotifierProvider.autoDispose
    .family<_EmploymentCardNotifier, _EmploymentCardUiState, String>(
  _EmploymentCardNotifier.new,
);

class _ActiveEmploymentCard extends ConsumerStatefulWidget {
  final String workerUid;
  final String businessId;
  final String? contractId;
  final bool isUrdu;
  final int noticeDays;

  const _ActiveEmploymentCard({
    required this.workerUid,
    required this.businessId,
    required this.contractId,
    required this.isUrdu,
    this.noticeDays = 7,
  });

  @override
  ConsumerState<_ActiveEmploymentCard> createState() =>
      _ActiveEmploymentCardState();
}

class _ActiveEmploymentCardState extends ConsumerState<_ActiveEmploymentCard> {
  String _partyType = 'business';
  String _partyId = '';
  String _partyName = '';
  String _partyPhone = '';
  String _roleTitle = '';
  int _monthlyAmount = 0;
  String _workAddress = '';
  String _shiftStr = '';
  String _workDays = '';
  String _startDate = '';
  String _trialEndDate = '';

  String get _cardKey =>
      '${widget.workerUid}_${widget.businessId}_${widget.contractId ?? ''}';

  String get _todayStr {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  String _fmtDate(dynamic val) {
    if (val is Timestamp) {
      final dt = val.toDate();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
    }
    return val?.toString().trim() ?? '';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = FirebaseFirestore.instance;
    try {
      if (widget.contractId != null && widget.contractId!.isNotEmpty) {
        final cSnap =
            await db.collection('contracts').doc(widget.contractId).get();
        if (cSnap.exists) {
          final cd = cSnap.data() ?? {};
          _partyType = (cd['partyType'] ?? 'business').toString();
          _partyId = (cd['partyId'] ?? widget.businessId).toString();
          _roleTitle = (cd['roleTitle'] ?? '').toString();
          _monthlyAmount = (cd['monthlyAmount'] as num?)?.toInt() ?? 0;
          _startDate = _fmtDate(cd['startDate']);
          _trialEndDate = _fmtDate(cd['trialEndsAt']);
          if (_trialEndDate.isEmpty && cd['startDate'] is Timestamp) {
            final tDays = (cd['trialDays'] as num?)?.toInt() ?? 3;
            _trialEndDate = _fmtDate(
              Timestamp.fromDate(
                (cd['startDate'] as Timestamp)
                    .toDate()
                    .add(Duration(days: tDays)),
              ),
            );
          }
          final shift = cd['shift'] is Map ? cd['shift'] as Map : {};
          final s1 = (shift['start'] ?? '').toString().trim();
          final s2 = (shift['end'] ?? '').toString().trim();
          if (s1.isNotEmpty && s2.isNotEmpty) _shiftStr = '$s1 - $s2';
          if (cd['workDays'] is List) {
            _workDays = (cd['workDays'] as List).join(', ');
          }
          if (cd['workAddress'] is Map) {
            final wa = cd['workAddress'] as Map;
            _workAddress = [wa['line'], wa['area'], wa['city']]
                .where((e) => e != null && e.toString().trim().isNotEmpty)
                .map((e) => e.toString().trim())
                .join(', ');
          }
          _partyPhone = (cd['clientPhone'] ?? '').toString().trim();
          if (mounted) {
            ref
                .read(_employmentCardUiProvider(_cardKey).notifier)
                .setHasEndRequest(cd['endRequest'] is Map);
          }
        }
      }

      if (_partyType == 'client') {
        final targetUid = _partyId.isNotEmpty ? _partyId : widget.businessId;
        final uSnap = await db.collection('users').doc(targetUid).get();
        _partyName = (uSnap.data()?['name'] ?? 'Client').toString();
        if (_partyPhone.isEmpty) {
          _partyPhone = (uSnap.data()?['phone'] ?? '').toString().trim();
        }
      } else {
        final bizSnap =
            await db.collection('businesses').doc(widget.businessId).get();
        _partyName =
            (bizSnap.data()?['companyName'] ?? 'Business Employer').toString();
        if (_partyPhone.isEmpty) {
          _partyPhone = (bizSnap.data()?['phone'] ?? '').toString().trim();
        }

        final attSnap = await db
            .collection('businesses')
            .doc(widget.businessId)
            .collection('attendance')
            .doc(_todayStr)
            .collection('records')
            .doc(widget.workerUid)
            .get();
        if (attSnap.exists && mounted) {
          ref.read(_employmentCardUiProvider(_cardKey).notifier).setLoaded(
                todayStatus: attSnap.data()?['status']?.toString(),
                checkIn: attSnap.data()?['checkIn']?.toString(),
                checkOut: attSnap.data()?['checkOut']?.toString(),
              );
        }
      }
      final targetId = _partyId.isNotEmpty ? _partyId : widget.businessId;
      if (targetId.isNotEmpty) {
        await ChatService().getOrCreateChatRoom(
          widget.workerUid,
          targetId,
          otherName: _partyName,
          jobTitle: _partyType == 'client'
              ? 'Monthly Contract'
              : (_roleTitle.isNotEmpty ? _roleTitle : 'Monthly Contract'),
          myRole: 'worker',
          otherRole: _partyType == 'client' ? 'client' : 'business',
        );
      }
    } catch (_) {}
    if (mounted) {
      ref.read(_employmentCardUiProvider(_cardKey).notifier).setLoading(false);
    }
  }

  Future<void> _requestEndContract() async {
    if (widget.contractId == null ||
        widget.contractId!.isEmpty ||
        ref.read(_employmentCardUiProvider(_cardKey)).submittingEnd) {
      return;
    }
    final ctrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          widget.isUrdu
              ? 'معاہدہ ختم کرنے کی درخواست'
              : 'Request to End Contract',
        ),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: widget.isUrdu
                ? 'وجہ درج کریں...'
                : 'Enter reason for ending contract...',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(widget.isUrdu ? 'منسوخ' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final t = ctrl.text.trim();
              if (t.isEmpty) return;
              Navigator.pop(ctx, t);
            },
            child: Text(widget.isUrdu ? 'جمع کروائیں' : 'Submit'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (reason == null || reason.isEmpty) return;

    ref
        .read(_employmentCardUiProvider(_cardKey).notifier)
        .setSubmittingEnd(true);
    try {
      final effectiveDate =
          DateTime.now().add(Duration(days: widget.noticeDays));
      await FirebaseFirestore.instance
          .collection('contracts')
          .doc(widget.contractId)
          .update({
        'endRequest': {
          'by': 'worker',
          'reason': reason,
          'requestedAt': FieldValue.serverTimestamp(),
          'effectiveDate': Timestamp.fromDate(effectiveDate),
        },
      });
      if (mounted) {
        ref
            .read(_employmentCardUiProvider(_cardKey).notifier)
            .setHasEndRequest(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isUrdu
                  ? 'معاہدہ ختم کرنے کی درخواست ایڈمن کو بھیج دی گئی ہے۔'
                  : 'End contract request submitted for admin review.',
            ),
            backgroundColor: AppColors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        ref
            .read(_employmentCardUiProvider(_cardKey).notifier)
            .setSubmittingEnd(false);
      }
    }
  }

  Future<void> _markSelfAttendance({required bool isCheckOut}) async {
    if (ref.read(_employmentCardUiProvider(_cardKey)).marking) return;
    ref.read(_employmentCardUiProvider(_cardKey).notifier).setMarking(true);
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final recRef = FirebaseFirestore.instance
        .collection('businesses')
        .doc(widget.businessId)
        .collection('attendance')
        .doc(_todayStr)
        .collection('records')
        .doc(widget.workerUid);

    try {
      if (!isCheckOut) {
        await recRef.set({
          'status': 'present',
          'checkIn': timeStr,
          'markedBy': 'self',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        if (mounted) {
          ref
              .read(_employmentCardUiProvider(_cardKey).notifier)
              .setCheckIn(status: 'present', time: timeStr);
        }
      } else {
        await recRef.set({
          'checkOut': timeStr,
          'markedBy': 'self',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        if (mounted) {
          ref
              .read(_employmentCardUiProvider(_cardKey).notifier)
              .setCheckOut(timeStr);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_employmentCardUiProvider(_cardKey).notifier).setMarking(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(_employmentCardUiProvider(_cardKey));
    if (uiState.loading) {
      return const SizedBox.shrink();
    }
    final checkIn = uiState.checkIn;
    final checkOut = uiState.checkOut;
    final todayStatus = uiState.todayStatus;
    final hasCheckedIn = checkIn != null && checkIn.isNotEmpty;
    final hasCheckedOut = checkOut != null && checkOut.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.green.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.business_center_outlined,
                  color: AppColors.green, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.isUrdu
                      ? 'فعال ماہانہ معاہدہ'
                      : 'Active Monthly Contract',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.green,
                  ),
                ),
              ),
              if (_monthlyAmount > 0)
                Text(
                  'Rs $_monthlyAmount/mo',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _partyName,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          if (_roleTitle.isNotEmpty)
            Text(
              _roleTitle,
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
          if (_workAddress.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Address: $_workAddress',
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
          ],
          if (_shiftStr.isNotEmpty || _workDays.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [_shiftStr, _workDays]
                  .where((s) => s.isNotEmpty)
                  .join(' • '),
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
          ],
          if (_startDate.isNotEmpty || _trialEndDate.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (_startDate.isNotEmpty) 'Start: $_startDate',
                if (_trialEndDate.isNotEmpty) 'Trial ends: $_trialEndDate',
              ].join(' • '),
              style: const TextStyle(fontSize: 11.5, color: Colors.blueGrey),
            ),
          ],
          if (_partyPhone.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => LocationNativeService.dialPhone(_partyPhone),
                  icon: const Icon(Icons.phone_outlined, size: 15),
                  label: Text(widget.isUrdu ? 'کال' : 'Call'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.green,
                    side: const BorderSide(color: AppColors.green),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ],
          if (_partyType == 'business') ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    hasCheckedOut
                        ? (widget.isUrdu
                            ? 'آج کی حاضری مکمل ($checkIn - $checkOut)'
                            : 'Checked out ($checkIn - $checkOut)')
                        : hasCheckedIn
                            ? (widget.isUrdu
                                ? 'چیک ان: $checkIn ($todayStatus)'
                                : 'Checked in at $checkIn')
                            : (widget.isUrdu
                                ? 'آج کا چیک ان باقی ہے'
                                : 'Not checked in today'),
                    style:
                        const TextStyle(fontSize: 11.5, color: Colors.blueGrey),
                  ),
                ),
                if (!hasCheckedOut)
                  ElevatedButton(
                    onPressed: uiState.marking
                        ? null
                        : () => _markSelfAttendance(isCheckOut: hasCheckedIn),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          hasCheckedIn ? AppColors.navy : AppColors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      hasCheckedIn
                          ? (widget.isUrdu ? 'چیک آؤٹ' : 'Check Out')
                          : (widget.isUrdu ? 'چیک ان' : 'Check In'),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
              ],
            ),
          ],
          if (widget.contractId != null && widget.contractId!.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: uiState.hasEndRequest || uiState.submittingEnd
                    ? null
                    : _requestEndContract,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade200),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
                child: Text(
                  uiState.hasEndRequest
                      ? (widget.isUrdu
                          ? 'معاہدہ ختم کرنے کی درخواست زیر غور ہے'
                          : 'End Contract Requested')
                      : (widget.isUrdu
                          ? 'معاہدہ ختم کرنے کی درخواست'
                          : 'Request to End Contract'),
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
