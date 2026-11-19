import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/booking/job_detail_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/booking_nav_widget/job_detail.dart';

class JobDetailsScreen extends ConsumerWidget {
  const JobDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobDetailsProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navy),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          strings.isUrdu ? 'کام کی تفصیلات' : 'Job Details',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: strings.changeBookingTitle,
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.clientBookingChange);
            },
            icon: const Icon(Icons.edit_calendar_outlined, color: AppColors.navy),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
                vertical: 15,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JobInfoCard(job: job),
                  const SizedBox(height: 12),

                  // Change / Reschedule Booking Button
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.clientBookingChange);
                      },
                      icon: const Icon(Icons.edit_calendar_outlined, size: 18, color: AppColors.navy),
                      label: Text(
                        strings.changeBookingTitle,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.navy, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  JobBidsHeading(bidCount: 5),
                  const SizedBox(height: 12),

                  ...job.bids.map(
                    (bid) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: JobBidCard(bid: bid),
                    ),
                  ),

                  const SizedBox(height: 12),

                  ViewAllBidsButton(
                    bidCount: 5,
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.clientAllBids);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
