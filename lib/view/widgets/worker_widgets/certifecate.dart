import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';

class CertificateInfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final Widget trailing;
  final bool hasBorderHighlight;
  final String? filePath;

  const CertificateInfoCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.subtitleColor,
    required this.trailing,
    this.hasBorderHighlight = false,
    this.filePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.wp(context, 4),
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasBorderHighlight
              ? AppColors.green
              : const Color(0xFFE5E7EB),
          width: hasBorderHighlight ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          if (filePath != null && File(filePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(filePath!),
                width: 38,
                height: 38,
                fit: BoxFit.cover,
              ),
            )
          else
            Icon(
              icon,
              size: Responsive.fontSize(context, 26),
              color: iconColor,
            ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 15),
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 12.5),
                    color: subtitleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          trailing,
        ],
      ),
    );
  }
}

class CertificateVerifiedIcon extends ConsumerWidget {
  const CertificateVerifiedIcon({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.green,
          width: 2,
        ),
      ),
      child: const Icon(
        Icons.check,
        color: AppColors.green,
        size: 18,
      ),
    );
  }
}

class CertificateUploadButton extends ConsumerWidget {
  final VoidCallback onTap;
  final String label;
  final bool isUploaded;

  const CertificateUploadButton({
    super.key,
    required this.onTap,
    this.label = 'Upload',
    this.isUploaded = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    String displayLabel = label;
    if (label == 'Upload') {
      displayLabel = isUrdu ? 'اپ لوڈ کریں' : 'Upload';
    } else if (label == 'Change') {
      displayLabel = isUrdu ? 'تبدیل کریں' : 'Change';
    }

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: isUploaded ? AppColors.green : AppColors.orange,
        side: BorderSide(
          color: isUploaded ? AppColors.green : const Color(0xFFFED7AA),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        minimumSize: const Size(60, 32),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      child: Text(
        displayLabel,
        style: TextStyle(
          fontSize: Responsive.fontSize(context, 13),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class CertificateIntroCard extends ConsumerWidget {
  const CertificateIntroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isUrdu ? 'اپنی مہارت دکھائیں، زیادہ کمائیں' : 'Show Your Skills, Earn More',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 16),
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isUrdu
                ? 'اپنے سرٹیفکیٹس اپ لوڈ کریں۔ تصدیق شدہ ورکرز کو کام کے زیادہ اور بہتر مواقع ملتے ہیں۔'
                : 'Upload your skill certificates. Verified workers can get more and better job opportunities.',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 13),
              color: const Color(0xFF6B7280),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}