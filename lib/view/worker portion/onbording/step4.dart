import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/certifecate.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/onbording/step4.dart';

class WorkerOnboardingStep4Screen extends ConsumerWidget {
  const WorkerOnboardingStep4Screen({super.key});

  void _completeProfile(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.workerVerification,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(workerReviewProvider);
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

                      const WorkerVerificationNotice(),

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
