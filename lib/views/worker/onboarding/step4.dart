import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker/onboarding/step4.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/onboarding/step4.dart';

class WorkerOnboardingStep4Screen extends ConsumerWidget {
  const WorkerOnboardingStep4Screen({super.key});

  Future<void> _completeProfile(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
          'onboarding': {'step': 'done'},
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.workerMainShell,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final strings = ref.watch(appStringsProvider);

    final List<WorkerReviewPhoto> photos = (worker?.portfolio ?? const [])
        .map((item) => WorkerReviewPhoto(
              imageUrl: (item['url'] ?? item['imageUrl'])?.toString(),
              icon: Icons.work_outline,
              backgroundColor: const Color(0xFF1E3A56),
              iconColor: Colors.white,
            ))
        .toList();

    final ratingVal = worker?.rating ?? 0.0;
    final ratingStr =
        ratingVal > 0 ? ratingVal.toStringAsFixed(1) : 'No Rating Yet';

    final profile = WorkerOnboardingReviewModel(
      name: worker?.fullName ?? '',
      category: (worker?.primaryCategoryId.isNotEmpty == true)
          ? worker!.primaryCategoryId
          : (worker?.profession ?? ''),
      experience: '${worker?.experienceYears ?? 0} Years',
      about: (worker?.about?.isNotEmpty == true)
          ? worker!.about!
          : (worker?.bio ?? ''),
      workArea: (worker?.workAreas.isNotEmpty == true)
          ? worker!.workAreas.first
          : ((worker?.workArea.isNotEmpty == true)
              ? worker!.workArea
              : (worker?.city ?? '')),
      photos: photos,
      ratingText: ratingStr,
    );

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerStep4Header(onBack: () => Navigator.maybePop(context)),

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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            strings.reviewYourProfile,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const WorkerStep4Dots(),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Text(
                        strings.reviewProfileSubtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 16),

                      WorkerPublicProfileCard(profile: profile),

                      const SizedBox(height: 16),

                      WorkerVerificationNotice(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.workerVerification,
                          );
                        },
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
                bottom: 12,
                top: 8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: WorkerCompleteProfileButton(
                    onPressed: () => _completeProfile(context),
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
