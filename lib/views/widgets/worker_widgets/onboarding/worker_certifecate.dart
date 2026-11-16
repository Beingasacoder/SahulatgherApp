import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/worker/onboarding/worker_certifecate_upload.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerCertificatesHeader extends ConsumerWidget {
  final VoidCallback onBack;
  final VoidCallback onMore;

  const WorkerCertificatesHeader({
    super.key,
    required this.onBack,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AppColors.navy, size: 22),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Expanded(
            child: Text(
              strings.isUrdu ? 'سرٹیفکیٹ اپ لوڈ' : 'Certificates Upload',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ),
          IconButton(
            onPressed: onMore,
            icon: const Icon(Icons.more_horiz, color: AppColors.navy, size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class WorkerCertificateInfoCard extends ConsumerWidget {
  const WorkerCertificateInfoCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isUrdu
                ? 'اپنی مہارت دکھائیں، زیادہ کمائیں'
                : 'Show Your Skills, Earn More',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isUrdu
                ? 'اپنے سرٹیفکیٹس اپ لوڈ کریں۔ تصدیق شدہ ورکرز کو کام کے زیادہ اور بہتر مواقع ملتے ہیں۔'
                : 'Upload your skill certificates. Verified workers can get more opportunities and better jobs.',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF6B7280),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerCertificateCard extends ConsumerWidget {
  final WorkerCertificateModel certificate;
  final VoidCallback? onUpload;

  const WorkerCertificateCard({
    super.key,
    required this.certificate,
    this.onUpload,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: certificate.isVerified
              ? AppColors.green
              : const Color(0xFFE5E7EB),
          width: certificate.isVerified ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(certificate.icon, size: 26, color: certificate.iconColor),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  certificate.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  certificate.subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: certificate.isVerified
                        ? AppColors.green
                        : const Color(0xFF9CA3AF),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (certificate.isVerified)
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.green, width: 2),
              ),
              child: const Icon(Icons.check, color: AppColors.green, size: 18),
            )
          else if (certificate.canUpload)
            _UploadCertificateButton(onTap: onUpload),
        ],
      ),
    );
  }
}

class _UploadCertificateButton extends ConsumerWidget {
  final VoidCallback? onTap;

  const _UploadCertificateButton({required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.orange,
        side: const BorderSide(color: Color(0xFFFED7AA)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minimumSize: const Size(60, 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: Text(
        strings.isUrdu ? 'اپ لوڈ کریں' : 'Upload',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class WorkerCertificateSubmitButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const WorkerCertificateSubmitButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          strings.isUrdu ? 'محفوظ کریں اور جمع کروائیں' : 'Save & Submit',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
