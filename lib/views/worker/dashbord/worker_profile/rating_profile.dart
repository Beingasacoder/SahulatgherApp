import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_bids.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_profile/rating_profile.dart';

class WorkerReviewsRatingsScreen extends ConsumerWidget {
  const WorkerReviewsRatingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(workerReviewsProvider);
    final breakdown = ref.watch(workerRatingBreakdownProvider);
    final selectedFilter = ref.watch(workerReviewsFilterProvider);
    final strings = ref.watch(appStringsProvider);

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

                      if (reviews.isEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 10),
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
                                Icons.star_outline_rounded,
                                size: 46,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                strings.isUrdu
                                    ? 'ابھی تک کوئی جائزے موصول نہیں ہوئے'
                                    : 'No reviews received yet',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                strings.isUrdu
                                    ? 'گاہکوں کی ریٹنگ اور تاثرات یہاں نظر آئیں گے'
                                    : 'Client ratings and feedback will appear here',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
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
