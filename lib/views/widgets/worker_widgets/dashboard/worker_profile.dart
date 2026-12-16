import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_profile.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerProfileHeader extends ConsumerWidget {
  final String name;
  final String profession;
  final String location;
  final String? profilePicUrl;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  const WorkerProfileHeader({
    super.key,
    required this.name,
    required this.profession,
    required this.location,
    this.profilePicUrl,
    required this.onBack,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      width: double.infinity,
      color: AppColors.splashBackground,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 10,
        bottom: 22,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                  ),
                ),
                Text(
                  strings.navProfile,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              color: const Color(0xFF28486A),
              image: (profilePicUrl != null && profilePicUrl!.trim().isNotEmpty)
                  ? DecorationImage(
                      image: NetworkImage(profilePicUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: (profilePicUrl == null || profilePicUrl!.trim().isEmpty)
                ? Center(
                    child: Text(
                      name.trim().isNotEmpty
                          ? name.trim()[0].toUpperCase()
                          : 'W',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$profession · $location',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerProfileStats extends ConsumerWidget {
  final WorkerProfileModelW profile;
  final VoidCallback onRatingTap;

  const WorkerProfileStats({
    super.key,
    required this.profile,
    required this.onRatingTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    final completedText = strings.isUrdu
        ? '${profile.completedJobs.replaceAll(RegExp(r'[^0-9]'), '')} کام'
        : profile.completedJobs;
    final expText = strings.isUrdu
        ? '${profile.experience.replaceAll(RegExp(r'[^0-9]'), '')} سال'
        : profile.experience;

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(strings.rating, '⭐ ${profile.rating}', onRatingTap),
          _divider(),
          _statItem(strings.completedLabel, completedText, null),
          _divider(),
          _statItem(strings.experienceLabel, expText, null),
        ],
      ),
    );
  }

  Widget _statItem(
    String label,
    String value,
    VoidCallback? onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 30,
      width: 1,
      color: const Color(0xFFE2E8F0),
    );
  }
}

class WorkerProfileSectionTitle extends StatelessWidget {
  final String title;

  const WorkerProfileSectionTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      ),
    );
  }
}

class WorkerProfileSkills extends StatelessWidget {
  final List<String> skills;

  const WorkerProfileSkills({
    super.key,
    required this.skills,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: skills.map((skill) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Text(
            skill,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.navy,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class WorkerProfileAbout extends StatelessWidget {
  final String about;

  const WorkerProfileAbout({
    super.key,
    required this.about,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      about,
      style: const TextStyle(
        fontSize: 13.5,
        color: Color(0xFF475569),
        height: 1.45,
      ),
    );
  }
}

class WorkerProfileReviewsButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const WorkerProfileReviewsButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          strings.viewReviewsAndRatings,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
