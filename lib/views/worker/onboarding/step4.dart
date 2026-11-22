import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/certifecate.dart';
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
          'onboarding': {'step': 'verification'},
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.workerVerification,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final fallbackProfile = ref.watch(workerReviewProvider);

    List<WorkerReviewPhoto> photos = [];
    if (worker?.portfolio.isNotEmpty == true) {
      photos = worker!.portfolio.map((item) {
        return WorkerReviewPhoto(
          imageUrl: item['url'] as String?,
          icon: Icons.work_outline,
          backgroundColor: const Color(0xFF1E3A56),
          iconColor: Colors.white,
        );
      }).toList();
    } else {
      photos = fallbackProfile.photos;
    }

    final ratingVal = worker?.rating ?? 0.0;
    final ratingStr =
        ratingVal > 0 ? ratingVal.toStringAsFixed(1) : 'Abhi Koi Rating Nahi';

    final profile = (worker != null && worker.fullName.isNotEmpty)
        ? WorkerOnboardingReviewModel(
            name: worker.fullName,
            category: worker.primaryCategoryId.isNotEmpty
                ? worker.primaryCategoryId
                : (worker.profession.isNotEmpty
                    ? worker.profession
                    : fallbackProfile.category),
            experience:
                '${worker.experienceYears > 0 ? worker.experienceYears : 3} Years',
            about: (worker.about != null && worker.about!.isNotEmpty)
                ? worker.about!
                : ((worker.bio != null && worker.bio!.isNotEmpty)
                    ? worker.bio!
                    : fallbackProfile.about),
            workArea: worker.workAreas.isNotEmpty
                ? worker.workAreas.first
                : (worker.workArea.isNotEmpty
                    ? worker.workArea
                    : (worker.city.isNotEmpty
                        ? worker.city
                        : fallbackProfile.workArea)),
            photos: photos,
            ratingText: ratingStr,
          )
        : fallbackProfile;

    final strings = ref.watch(appStringsProvider);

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
