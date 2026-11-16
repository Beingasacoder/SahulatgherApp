import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/worker_bids.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/worker%20profile/worker_rating.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker_dashbord.dart';

class WorkerRateClientScreen extends ConsumerStatefulWidget {
  const WorkerRateClientScreen({super.key});

  @override
  ConsumerState<WorkerRateClientScreen> createState() =>
      _WorkerRateClientScreenState();
}

class _WorkerRateClientScreenState
    extends ConsumerState<WorkerRateClientScreen> {
  final TextEditingController _feedbackController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _feedbackController.text = ref.read(workerRateClientProvider).feedback;
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _submitRating() {
    final ratingData = ref.read(workerRateClientProvider);
    final strings = ref.read(appStringsProvider);

    // Demo submission: connect this data to your backend when available.
    debugPrint('Rating: ${ratingData.rating}');
    debugPrint('Tags: ${ratingData.selectedTags}');
    debugPrint('Feedback: ${ratingData.feedback}');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.isUrdu
              ? 'کلائنٹ کی ریٹنگ کامیابی سے جمع ہو گئی!'
              : 'Client rating submitted successfully!',
        ),
        backgroundColor: AppColors.green,
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WorkerDashboardScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);
    final ratingState = ref.watch(workerRateClientProvider);
    final notifier = ref.read(workerRateClientProvider.notifier);
    final strings = ref.watch(appStringsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerRateClientHeader(onBack: () => Navigator.maybePop(context)),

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
                      Text(
                        strings.isUrdu
                            ? 'اپنے تجربے کی بنیاد پر کلائنٹ کو ریٹنگ دیں۔ آپ کی رائے محفوظ کمیونٹی برقرار رکھنے میں مدد کرتی ہے۔'
                            : 'Rate the client based on your experience. '
                                'Your feedback helps maintain a safe community.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),

                      const WorkerRateClientInfoCard(),
                      const SizedBox(height: 20),

                      WorkerRatingStars(
                        selectedRating: ratingState.rating,
                        onRatingChanged: notifier.updateRating,
                      ),
                      const SizedBox(height: 24),

                      WorkerFeedbackTags(
                        tags: WorkerRateClientNotifier.feedbackTags,
                        selectedTags: ratingState.selectedTags,
                        onTagTap: notifier.toggleTag,
                      ),
                      const SizedBox(height: 20),

                      WorkerFeedbackField(
                        controller: _feedbackController,
                        onChanged: notifier.updateFeedback,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.only(
                left: horizontalPadding,
                right: horizontalPadding,
                bottom: 16,
                top: 8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: WorkerSubmitRatingButton(onPressed: _submitRating),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
