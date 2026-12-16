import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/common/network_photo_gallery.dart';

class WorkerJobDetailsHeader extends ConsumerWidget {
  final VoidCallback onBack;

  const WorkerJobDetailsHeader({super.key, required this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AppColors.navy, size: 22),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Text(
            strings.jobDetails,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(width: 24),
        ],
      ),
    );
  }
}

class WorkerJobStatusRow extends ConsumerWidget {
  final bool isUrgent;
  final String postedTime;

  const WorkerJobStatusRow({
    super.key,
    required this.isUrgent,
    required this.postedTime,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (isUrgent)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3EB),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              strings.urgent,
              style: const TextStyle(
                color: AppColors.orange,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          const SizedBox.shrink(),
        Text(
          postedTime,
          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
        ),
      ],
    );
  }
}

class WorkerJobInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const WorkerJobInfoRow({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF6B7280)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF4B5563),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class WorkerJobStatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const WorkerJobStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerJobSectionTitle extends StatelessWidget {
  final String title;

  const WorkerJobSectionTitle({super.key, required this.title});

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

class WorkerJobSkills extends StatelessWidget {
  final List<String> skills;

  const WorkerJobSkills({super.key, required this.skills});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: skills.map((skill) {
        return WorkerJobSkillTag(label: skill);
      }).toList(),
    );
  }
}

class WorkerJobSkillTag extends StatelessWidget {
  final String label;

  const WorkerJobSkillTag({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF4B5563),
        ),
      ),
    );
  }
}

class WorkerJobDetailsContent extends ConsumerWidget {
  final WorkerJobDetailsModel job;

  const WorkerJobDetailsContent({super.key, required this.job});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WorkerJobStatusRow(
          isUrgent: job.isUrgent,
          postedTime: job.localizedPostedTime(isUrdu),
        ),
        const SizedBox(height: 12),
        Text(
          job.localizedTitle(isUrdu),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 10),
        WorkerJobInfoRow(
          icon: Icons.person_outline_rounded,
          text: '${job.clientName} (${strings.client})',
        ),
        const SizedBox(height: 6),
        WorkerJobInfoRow(
          icon: Icons.location_on_outlined,
          text: job.localizedLocation(isUrdu),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: WorkerJobStatCard(
                title: strings.estimatedBudget,
                value: job.localizedBudget(isUrdu),
                valueColor: AppColors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: WorkerJobStatCard(
                title: strings.timeFrame,
                value: job.localizedTimeFrame(isUrdu),
                valueColor: AppColors.navy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        WorkerJobSectionTitle(title: strings.description),
        const SizedBox(height: 8),
        Text(
          job.localizedDescription(isUrdu),
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF4B5563),
            height: 1.5,
          ),
        ),
        if (job.photos.isNotEmpty) ...[
          const SizedBox(height: 20),
          WorkerJobSectionTitle(
            title: isUrdu ? 'کام کی تصاویر' : 'Job Photos',
          ),
          const SizedBox(height: 10),
          NetworkPhotoGallery(urls: job.photos, itemSize: 84),
        ],
        const SizedBox(height: 24),
        WorkerJobSectionTitle(title: strings.requiredSkills),
        const SizedBox(height: 12),
        WorkerJobSkills(skills: job.localizedSkills(isUrdu)),
        const SizedBox(height: 24),
      ],
    );
  }
}

class WorkerJobActionButtons extends ConsumerWidget {
  final VoidCallback onSubmitBid;
  final bool hasSubmittedBid;
  final VoidCallback? onCancelBid;
  final VoidCallback? onUpdateBid;

  const WorkerJobActionButtons({
    super.key,
    required this.onSubmitBid,
    this.hasSubmittedBid = false,
    this.onCancelBid,
    this.onUpdateBid,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: OutlinedButton(
            onPressed: hasSubmittedBid ? onCancelBid : onSubmitBid,
            style: OutlinedButton.styleFrom(
              foregroundColor:
                  hasSubmittedBid ? const Color(0xFFDC2626) : AppColors.orange,
              side: BorderSide(
                color: hasSubmittedBid
                    ? const Color(0xFFDC2626)
                    : AppColors.orange,
                width: 1.5,
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              hasSubmittedBid
                  ? (isUrdu ? 'بولی منسوخ کریں' : 'Cancel Bid')
                  : strings.submitBid,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: ElevatedButton(
            onPressed: hasSubmittedBid ? onUpdateBid : onSubmitBid,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  hasSubmittedBid ? AppColors.navy : AppColors.green,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              hasSubmittedBid
                  ? (isUrdu ? 'بولی اپڈیٹ کریں' : 'Update Bid')
                  : strings.applyNow,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
