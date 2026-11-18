import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/dashbord_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/worker_profile.dart';
import 'package:sahulatgher/views/worker/dashbord/profile/profile_edit.dart';
import 'package:sahulatgher/views/worker/dashbord/worker_profile/rating_profile.dart';

class WorkerMeraProfileScreen extends ConsumerWidget {
  const WorkerMeraProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(workerProfileProviderA);
    final strings = ref.watch(appStringsProvider);
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final userProfile = ref.watch(currentUserProfileProvider).value;

    final workerName = (worker?.name != null && worker!.name.trim().isNotEmpty)
        ? worker.name.trim()
        : ((userProfile?.name != null && userProfile!.name!.trim().isNotEmpty)
            ? userProfile.name!.trim()
            : (strings.isUrdu ? 'کاریگر' : 'Worker'));
    final workerProfession = (worker?.profession != null &&
            worker!.profession.trim().isNotEmpty)
        ? worker.profession.trim()
        : (strings.isUrdu ? 'ماہر کاریگر' : 'Skilled Worker');
    final workerLocation = (worker?.city != null && worker!.city.trim().isNotEmpty)
        ? '${worker.city.trim()}, Pakistan'
        : ((userProfile?.city != null && userProfile!.city!.trim().isNotEmpty)
            ? '${userProfile.city!.trim()}, Pakistan'
            : (strings.isUrdu ? 'پاکستان' : 'Pakistan'));
    final workerSkills = (worker?.skills != null && worker!.skills.isNotEmpty)
        ? worker.skills
        : (strings.isUrdu
            ? [
                'گھریلو وائرنگ',
                'یو پی ایس مرمت',
                'اے سی فٹنگ',
                'چھت کا پنکھا',
                'بریکر ریپئر',
              ]
            : profile.skills);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    void openReviews() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const WorkerReviewsRatingsScreen(),
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            WorkerProfileHeader(
              name: workerName,
              profession: workerProfession,
              location: workerLocation,
              profilePicUrl: worker?.profilePicUrl,
              onBack: () => Navigator.maybePop(context),
              onEdit: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WorkerProfileEditScreen(),
                  ),
                );
              },
            ),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.all(horizontalPadding),
                    children: [
                      WorkerProfileStats(
                        profile: profile,
                        onRatingTap: openReviews,
                      ),

                      const SizedBox(height: 18),

                      WorkerProfileSectionTitle(
                        title: strings.professionalSkills,
                      ),

                      const SizedBox(height: 10),

                      WorkerProfileSkills(
                        skills: workerSkills,
                      ),

                      const SizedBox(height: 20),

                      WorkerProfileSectionTitle(title: strings.about),

                      const SizedBox(height: 8),

                      WorkerProfileAbout(
                        about: strings.isUrdu
                            ? 'میں گزشتہ 5 سالوں سے لاہور میں گھریلو اور تجارتی الیکٹریکل سروسز فراہم کر رہا ہوں۔ معیاری کام، گاہک کی تسلی اور مناسب ریٹس میری ترجیح ہیں۔'
                            : profile.about,
                      ),

                      const SizedBox(height: 20),

                      WorkerProfileReviewsButton(onPressed: openReviews),

                      const SizedBox(height: 14),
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
