import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/views/widgets/rating_widget.dart';

class _ReviewSubmittingNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setSubmitting(bool value) => state = value;
}

final _reviewSubmittingProvider =
    NotifierProvider.autoDispose<_ReviewSubmittingNotifier, bool>(
  _ReviewSubmittingNotifier.new,
);

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final TextEditingController reviewController = TextEditingController();
  bool _checkedAlreadyReviewed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirectIfAlreadyReviewed());
  }

  Future<void> _redirectIfAlreadyReviewed() async {
    if (_checkedAlreadyReviewed || !mounted) return;
    _checkedAlreadyReviewed = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final bookingId = (args?['bookingId'] as String?)?.trim() ?? '';
    final contractId = (args?['contractId'] as String?)?.trim() ?? '';
    final docId = contractId.isNotEmpty
        ? '${contractId}_client_to_worker'
        : (bookingId.isNotEmpty ? '${bookingId}_client_to_worker' : '');
    if (docId.isEmpty) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('reviews')
          .doc(docId)
          .get();
      if (!mounted || !snap.exists) return;
      if (bookingId.isNotEmpty) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.clientReceipt,
          arguments: bookingId,
        );
      } else {
        Navigator.maybePop(context);
      }
    } catch (_) {}
  }

  Future<void> _submitReview(Map<String, dynamic>? args) async {
    final rating = ref.read(reviewProvider);

    if (rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating first')),
      );
      return;
    }

    final review = reviewController.text.trim();
    final bookingId = (args?['bookingId'] as String?)?.trim() ?? '';
    final contractId = (args?['contractId'] as String?)?.trim() ?? '';
    final workerId = (args?['workerId'] as String?)?.trim() ?? '';
    final user = ref.read(firebaseUserProvider).value;

    ref.read(_reviewSubmittingProvider.notifier).setSubmitting(true);
    try {
      if (contractId.isNotEmpty && user != null) {
        final db = FirebaseFirestore.instance;
        final revRef =
            db.collection('reviews').doc('${contractId}_client_to_worker');
        final workerRef =
            workerId.isNotEmpty ? db.collection('workers').doc(workerId) : null;
        await db.runTransaction((tx) async {
          final existing = await tx.get(revRef);
          if (existing.exists) {
            throw Exception('You have already rated this contract.');
          }
          DocumentSnapshot<Map<String, dynamic>>? wSnap;
          if (workerRef != null) {
            wSnap = await tx.get(workerRef);
          }
          tx.set(revRef, {
            'contractId': contractId,
            'fromUid': user.uid,
            'toUid': workerId,
            'direction': 'client_to_worker',
            'rating': rating.toDouble(),
            'tags': const <String>[],
            'text': review,
            'createdAt': FieldValue.serverTimestamp(),
          });
          if (workerRef != null && wSnap != null && wSnap.exists) {
            final wd = wSnap.data() ?? {};
            final rMap = wd['rating'] is Map
                ? Map<String, dynamic>.from(wd['rating'] as Map)
                : <String, dynamic>{};
            final oldSum = (rMap['sum'] as num?)?.toDouble() ?? 0.0;
            final oldCount = (rMap['count'] as num?)?.toInt() ?? 0;
            final newSum = oldSum + rating.toDouble();
            final newCount = oldCount + 1;
            final newAvg = double.parse((newSum / newCount).toStringAsFixed(2));
            tx.update(workerRef, {
              'rating': {'sum': newSum, 'count': newCount, 'avg': newAvg},
            });
          }
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you for your review!'),
            backgroundColor: AppColors.green,
          ),
        );
        Navigator.maybePop(context);
        return;
      }

      if (bookingId.isNotEmpty && user != null) {
        await ref.read(bookingServiceProvider).submitClientReviewTransaction(
              bookingId: bookingId,
              clientId: user.uid,
              workerId: workerId,
              rating: rating.toDouble(),
              text: review,
            );
      }

      if (!mounted) return;
      if (bookingId.isNotEmpty) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.clientReceipt,
          arguments: bookingId,
        );
      } else {
        Navigator.pushNamed(context, AppRoutes.clientReceipt);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_reviewSubmittingProvider.notifier).setSubmitting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final horizontalPadding = Responsive.horizontalPadding(context);
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final args = routeArgs is Map<String, dynamic>
        ? routeArgs
        : (routeArgs is String ? {'bookingId': routeArgs} : null);
    final rawWName = (args?['workerName'] as String?)?.trim() ?? '';
    final workerName =
        rawWName.isNotEmpty ? rawWName : (strings.isUrdu ? 'کاریگر' : 'Worker');
    final workerPhoto = (args?['workerPhoto'] ?? args?['photoUrl']) as String?;
    final rawService = (args?['service'] as String?)?.trim() ?? '';
    final service =
        rawService.isNotEmpty ? rawService : (strings.isUrdu ? 'سروس' : 'Service');
    final parts =
        workerName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.isEmpty
        ? 'W'
        : (parts.length >= 2
            ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
            : parts[0].substring(0, 1).toUpperCase());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ReviewHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding - 7,
                  vertical: 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: Responsive.contentMaxWidth(context),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: const Color(0xFFDCEBE3),
                          backgroundImage:
                              (workerPhoto != null && workerPhoto.isNotEmpty)
                                  ? NetworkImage(workerPhoto)
                                  : null,
                          child: (workerPhoto == null || workerPhoto.isEmpty)
                              ? Text(
                                  initials,
                                  style: const TextStyle(
                                    color: AppColors.green,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 11),
                        Text(
                          workerName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          service,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const RatingStars(),
                        const SizedBox(height: 19),
                        SizedBox(
                          height: 96,
                          child: ReviewTextField(controller: reviewController),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: Responsive.buttonHeight(context),
                          child: ElevatedButton(
                            onPressed: ref.watch(_reviewSubmittingProvider)
                                ? null
                                : () => _submitReview(args),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            child: Text(
                              ref.watch(_reviewSubmittingProvider)
                                  ? 'Submitting...'
                                  : 'Submit Reviews',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }
}
