import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/theme.dart';

class WorkerProfileHeader extends StatelessWidget {
  final WorkerDetailModel worker;
  final VoidCallback onBack;
  final VoidCallback onShare;

  const WorkerProfileHeader({
    super.key,
    required this.worker,
    required this.onBack,
    required this.onShare,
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
                  _HeaderButton(icon: Icons.share_outlined, onTap: onShare),
                ],
              ),
            ),

            const SizedBox(height: 8),

            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: Colors.white,
              child: Text(
                worker.initials,
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: Responsive.fontSize(context, 26),
                  fontWeight: FontWeight.bold,
                ),
              ),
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

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: CircleAvatar(
        radius: 19,
        backgroundColor: const Color(0xFF355672),
        child: Icon(icon, color: Colors.white, size: 19),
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
    return Row(
      children: [
        Expanded(
          child: _StatItem(
            title: '${worker.rating} ★',
            subtitle: '${worker.totalReviews} ${strings.reviews}',
          ),
        ),
        Expanded(
          child: _StatItem(title: worker.experience, subtitle: strings.experience),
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
                  strings.isUrdu ? 'روپے $price' : 'Rs $price',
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
                child: Text(
                  review.customerName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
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
