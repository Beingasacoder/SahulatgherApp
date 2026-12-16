import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/theme.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class WorkerProfileHeader extends StatelessWidget {
  final WorkerDetailModel worker;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final bool isSaved;
  final VoidCallback? onToggleSave;

  const WorkerProfileHeader({
    super.key,
    required this.worker,
    required this.onBack,
    required this.onShare,
    this.isSaved = false,
    this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    final avatarRadius = Responsive.wp(context, 14);

    return Container(
      width: double.infinity,
      color: AppColors.navy,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _HeaderButton(icon: Icons.arrow_back, onTap: onBack),
                  Row(
                    children: [
                      const _LanguageTogglePill(),
                      const SizedBox(width: 8),
                      if (onToggleSave != null) ...[
                        _HeaderButton(
                          icon: isSaved ? Icons.favorite : Icons.favorite_border,
                          iconColor: isSaved ? Colors.redAccent : Colors.white,
                          onTap: onToggleSave!,
                        ),
                        const SizedBox(width: 8),
                      ],
                      _HeaderButton(icon: Icons.share_outlined, onTap: onShare),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: Colors.white,
              backgroundImage:
                  (worker.photoUrl != null && worker.photoUrl!.isNotEmpty)
                      ? NetworkImage(worker.photoUrl!)
                      : null,
              child: (worker.photoUrl == null || worker.photoUrl!.isEmpty)
                  ? Text(
                      worker.initials,
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: Responsive.fontSize(context, 26),
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),

            const SizedBox(height: 14),

            Text(
              worker.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: Responsive.fontSize(context, 21),
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              worker.profession,
              style: const TextStyle(color: Color(0xFF9FC2DE), fontSize: 13),
            ),

            const SizedBox(height: 13),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: worker.verificationBadges.map((badge) {
                return _VerificationBadge(title: badge);
              }).toList(),
            ),

            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}

class _LanguageTogglePill extends ConsumerWidget {
  const _LanguageTogglePill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLang = ref.watch(languageProvider);
    final isUrdu = currentLang == AppLanguage.urdu;

    return InkWell(
      onTap: () async {
        final newLang = isUrdu ? AppLanguage.english : AppLanguage.urdu;
        ref.read(languageProvider.notifier).selectLanguage(newLang);
        final user = ref.read(firebaseUserProvider).value;
        if (user != null) {
          final code = newLang == AppLanguage.urdu ? 'ur' : 'en';
          await ref
              .read(firestoreServiceProvider)
              .updateUserFields(user.uid, {'language': code});
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF355672),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, color: Colors.white, size: 14),
            const SizedBox(width: 4),
            Text(
              isUrdu ? 'اردو' : 'EN',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _HeaderButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: CircleAvatar(
        radius: 19,
        backgroundColor: const Color(0xFF355672),
        child: Icon(icon, color: iconColor, size: 19),
      ),
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  final String title;

  const _VerificationBadge({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.greenLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified, color: AppColors.green, size: 14),
          const SizedBox(width: 5),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerStats extends ConsumerWidget {
  final WorkerDetailModel worker;

  const WorkerStats({super.key, required this.worker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final exp = isUrdu
        ? worker.experience.replaceAll('yrs', 'سال').replaceAll('yr', 'سال')
        : worker.experience;

    return Row(
      children: [
        Expanded(
          child: _StatItem(
            title: '${worker.rating} ★',
            subtitle: '${worker.totalReviews} ${strings.reviews}',
          ),
        ),
        Expanded(
          child: _StatItem(title: exp, subtitle: strings.experience),
        ),
        Expanded(
          child: _StatItem(
            title: worker.completedJobs,
            subtitle: strings.jobsCompleted,
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String subtitle;

  const _StatItem({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 16),
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textGrey, fontSize: 11),
        ),
      ],
    );
  }
}

class WorkerPriceCard extends ConsumerWidget {
  final String price;

  const WorkerPriceCard({super.key, required this.price});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final rawNumber = price.replaceAll(RegExp(r'[^0-9]'), '');
    final displayPrice = rawNumber.isNotEmpty ? rawNumber : '800';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.isUrdu ? 'روپے $displayPrice' : 'Rs $displayPrice',
                  style: const TextStyle(
                    color: AppColors.green,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.startingPricePerVisit,
                  style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.navy),
        ],
      ),
    );
  }
}

class WorkerReviewCard extends StatelessWidget {
  final WorkerReviewModel review;

  const WorkerReviewCard({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.greenLight,
                child: Text(
                  review.initials,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.customerName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          size: 13,
                          color: AppColors.green,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          review.isUrdu ? 'تصدیق شدہ کلائنٹ' : 'Verified Client',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange, size: 17),
              const SizedBox(width: 4),
              Text(
                review.rating,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                '· ${review.date}',
                style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Text(
            review.comment,
            style: const TextStyle(
              color: AppColors.textGrey,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
