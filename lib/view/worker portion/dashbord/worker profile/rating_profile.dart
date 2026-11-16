import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/worker_bids.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/worker%20profile/rating_profile.dart';

class WorkerReviewsRatingsScreen extends ConsumerWidget {
  const WorkerReviewsRatingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(workerReviewsProvider);
    final breakdown = ref.watch(workerRatingBreakdownProvider);
    final selectedFilter = ref.watch(workerReviewsFilterProvider);

    final maxWidth = Responsive.contentMaxWidth(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerReviewsHeader(onBack: () => Navigator.maybePop(context)),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                      vertical: 16,
                    ),
                    children: [
                      WorkerRatingSummary(breakdown: breakdown),

                      const SizedBox(height: 20),

                      WorkerReviewFilters(
                        selectedIndex: selectedFilter,
                        onChanged: (index) {
                          ref.read(workerReviewsFilterProvider.notifier).state =
                              index;
                        },
                      ),

                      const SizedBox(height: 20),

                      ...reviews.map(
                        (review) => Padding(
                          key: ValueKey(review.id),
                          padding: const EdgeInsets.only(bottom: 14),
                          child: WorkerReviewCard(review: review),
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
