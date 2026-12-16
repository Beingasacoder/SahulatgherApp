import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_bids.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_profile/worker_rating.dart';

final _rateClientUserDocProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, clientId) async {
  if (clientId.isEmpty) return null;
  try {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(clientId)
        .get();
    return doc.data();
  } catch (_) {
    return null;
  }
});

class _WorkerRateClientSubmittingNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setSubmitting(bool value) => state = value;
}

final _workerRateClientSubmittingProvider =
    NotifierProvider.autoDispose<_WorkerRateClientSubmittingNotifier, bool>(
  _WorkerRateClientSubmittingNotifier.new,
);

class WorkerRateClientScreen extends ConsumerStatefulWidget {
  final String? bookingId;
  final String? clientId;

  const WorkerRateClientScreen({
    super.key,
    this.bookingId,
    this.clientId,
  });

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

  Future<void> _submitRating() async {
    final ratingData = ref.read(workerRateClientProvider);
    final strings = ref.read(appStringsProvider);
    final user = ref.read(firebaseUserProvider).value;

    final liveBooking = widget.bookingId != null
        ? ref.read(singleBookingStreamProvider(widget.bookingId!)).value
        : null;
    final effectiveClientId = widget.clientId ?? liveBooking?.clientId;

    if (user != null &&
        widget.bookingId != null &&
        effectiveClientId != null &&
        effectiveClientId.isNotEmpty) {
      ref
          .read(_workerRateClientSubmittingProvider.notifier)
          .setSubmitting(true);
      try {
        await ref.read(bookingServiceProvider).submitClientReview(
              bookingId: widget.bookingId!,
              workerId: user.uid,
              clientId: effectiveClientId,
              rating: ratingData.rating.toDouble(),
              tags: ratingData.selectedTags.toList(),
              text: _feedbackController.text.trim(),
            );
      } catch (e) {
        if (mounted) {
          ref
              .read(_workerRateClientSubmittingProvider.notifier)
              .setSubmitting(false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving review: $e'),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
        return;
      } finally {
        if (mounted) {
          ref
              .read(_workerRateClientSubmittingProvider.notifier)
              .setSubmitting(false);
        }
      }
    }

    if (!mounted) return;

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

    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
      AppRoutes.workerMainShell,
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

    final liveBooking =
        (widget.bookingId != null && widget.bookingId!.isNotEmpty)
            ? ref.watch(singleBookingStreamProvider(widget.bookingId!)).value
            : null;
    final effectiveClientId = widget.clientId ?? liveBooking?.clientId ?? '';
    final clientDoc = effectiveClientId.isNotEmpty
        ? ref.watch(_rateClientUserDocProvider(effectiveClientId)).value
        : null;

    final bookingClientName = liveBooking?.clientName?.trim() ?? '';
    final docClientName = (clientDoc?['name'] as String?)?.trim() ?? '';
    final hasRealBookingName = bookingClientName.isNotEmpty &&
        bookingClientName.toLowerCase() != 'client' &&
        bookingClientName.toLowerCase() != 'customer';
    final clientName = hasRealBookingName
        ? bookingClientName
        : (docClientName.isNotEmpty
            ? docClientName
            : (strings.isUrdu ? 'کلائنٹ' : 'Client'));
    final clientPhoto = (clientDoc?['photoUrl'] as String?) ??
        (clientDoc?['profilePicUrl'] as String?);
    final serviceTitle = liveBooking?.serviceTitle.isNotEmpty == true
        ? liveBooking!.serviceTitle
        : (liveBooking?.service ?? '');
    final address = liveBooking?.address ?? '';
    final subtitle =
        [serviceTitle, address].where((s) => s.trim().isNotEmpty).join(' — ');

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
                      WorkerRateClientInfoCard(
                        clientName: clientName,
                        photoUrl: clientPhoto,
                        subtitle: subtitle,
                      ),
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
                  child: ref.watch(_workerRateClientSubmittingProvider)
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.green,
                          ),
                        )
                      : WorkerSubmitRatingButton(onPressed: _submitRating),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
