import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker/onboarding/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/my_bids_provider.dart';

class WorkerDashboardHeader extends ConsumerWidget {
  final WorkerDashboardModel dashboard;
  final String? customWorkerName;
  final String? profilePicUrl;
  final bool isOnline;
  final ValueChanged<bool> onOnlineChanged;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;
  final VoidCallback onAvailabilityTap;

  const WorkerDashboardHeader({
    super.key,
    required this.dashboard,
    this.customWorkerName,
    this.profilePicUrl,
    required this.isOnline,
    required this.onOnlineChanged,
    required this.onNotificationTap,
    required this.onProfileTap,
    required this.onAvailabilityTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final customName = customWorkerName?.trim();
    final displayName = (customName != null && customName.isNotEmpty)
        ? customName
        : (dashboard.workerName.isNotEmpty
            ? dashboard.workerName
            : (strings.isUrdu ? 'کاریگر' : 'Worker'));
    final displayGreeting =
        strings.isUrdu ? 'السلام علیکم،' : 'Assalam-o-Alaikum,';
    final pic = profilePicUrl?.trim();
    final hasPic = pic != null && pic.isNotEmpty;

    return Container(
      width: double.infinity,
      color: AppColors.splashBackground,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 12,
        bottom: 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.contentMaxWidth(context),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.horizontalPadding(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Greeting & Name on Left, Avatar on Right
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayGreeting,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: Responsive.fontSize(context, 20),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onProfileTap,
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            color: const Color(0xFF28486A),
                            image: hasPic
                                ? DecorationImage(
                                    image: NetworkImage(pic),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: !hasPic
                              ? Center(
                                  child: Text(
                                    displayName.trim().isNotEmpty
                                        ? displayName.trim()[0].toUpperCase()
                                        : 'W',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Availability status bar with online dot & switch
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A5F),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: onAvailabilityTap,
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isOnline
                                          ? const Color(0xFF22C55E)
                                          : const Color(0xFF94A3B8),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isOnline
                                          ? (strings.isUrdu
                                              ? 'کام کے لیے تیار (آن لائن)'
                                              : 'Available for work (Online)')
                                          : (strings.isUrdu
                                              ? 'آف لائن'
                                              : 'Offline'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Transform.scale(
                        scale: 0.8,
                        child: CupertinoSwitch(
                          value: isOnline,
                          activeTrackColor: AppColors.green,
                          onChanged: onOnlineChanged,
                        ),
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

class WorkerDashboardMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;
  final VoidCallback? onTap;

  const WorkerDashboardMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: card,
        ),
      );
    }

    return card;
  }
}

class WorkerDashboardActionButton extends StatelessWidget {
  final String title;
  final Color backgroundColor;
  final VoidCallback onTap;

  const WorkerDashboardActionButton({
    super.key,
    required this.title,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class WorkerDashboardJobCard extends ConsumerWidget {
  final WorkerDashboardJob job;
  final VoidCallback onTap;
  final VoidCallback? onBidTap;

  const WorkerDashboardJobCard({
    super.key,
    required this.job,
    required this.onTap,
    this.onBidTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rawCategory = job.category.trim();
    final category =
        rawCategory.isNotEmpty ? rawCategory.toUpperCase() : 'ELECTRICIAN';
    final rawBudget = job.estimatedBudget.trim();
    final budget = rawBudget.isNotEmpty ? rawBudget : 'Rs 1,200 Budget';
    final displayBudget = budget.contains('Budget') ? budget : '$budget Budget';
    final rawPostedTime = job.postedTime.trim();
    final postedTime = rawPostedTime.isNotEmpty ? rawPostedTime : '5 mins ago';
    final rawTitle = job.title.trim();
    final title = rawTitle.isNotEmpty ? rawTitle : 'Job Details';
    final rawLocation = job.location.trim();
    final location =
        rawLocation.isNotEmpty ? rawLocation : 'Location not specified';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDBEAFE), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x061D4ED8),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Tappable Area (Card info / details)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top tag row: ELECTRICIAN | Budget | Time / Status
                    Row(
                      children: [
                        // Category Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDBEAFE),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(
                              color: Color(0xFF1D4ED8),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Budget
                        Expanded(
                          child: Text(
                            displayBudget,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ),

                        // Posted Time
                        Text(
                          postedTime,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Job Title
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Location
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        if (job.distanceKm != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${job.distanceKm!.toStringAsFixed(1)} km',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 4),

          // Bottom Action: Compact [Place a Bid] / [Update Bid] Button on left corner
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Builder(
                builder: (context) {
                  final strings = ref.watch(appStringsProvider);
                  final hasBid = ref.watch(myBidsProvider).bids.any(
                        (b) =>
                            b.jobId == job.id &&
                            b.status != BidStatus.withdrawn,
                      );
                  return SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      onPressed: onBidTap ?? onTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasBid
                            ? AppColors.green
                            : AppColors.splashBackground,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 10),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        hasBid
                            ? (strings.isUrdu
                                ? 'بولی اپڈیٹ کریں'
                                : 'Update Bid')
                            : (strings.isUrdu ? 'بولی لگائیں' : 'Place a Bid'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
