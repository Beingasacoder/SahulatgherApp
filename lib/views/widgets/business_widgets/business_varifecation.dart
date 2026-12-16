import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/business/profile_managment/profile_and_settings.dart';

class VerificationHeader extends ConsumerWidget {
  const VerificationHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    return Container(
      height: 48,
      color: AppColors.navy,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BusinessProfileSettingsScreen(),
                  ),
                );
              }
            },
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          ),
          Expanded(
            child: Text(
              strings.companyVerification,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(Icons.more_horiz, color: Colors.white),
        ],
      ),
    );
  }
}

class VerificationInfoBanner extends ConsumerWidget {
  const VerificationInfoBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6FF),
        border: Border.all(color: const Color(0xFFBBD5FF)),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_outlined, color: Color(0xFF1749C8), size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              strings.companyVerificationBanner,
              style: const TextStyle(
                color: Color(0xFF1749C8),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VerificationDocumentCard extends ConsumerWidget {
  final String title;
  final String description;
  final String docStatus; // none | uploaded | approved | rejected
  final String? rejectReason;
  final String? subtitleDetail;
  final bool isUploading;
  final VoidCallback? onUpload;

  const VerificationDocumentCard({
    super.key,
    required this.title,
    required this.description,
    this.docStatus = 'none',
    this.rejectReason,
    this.subtitleDetail,
    this.isUploading = false,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isApproved = docStatus == 'approved';
    final isUploaded = docStatus == 'uploaded' || isApproved;
    final isRejected = docStatus == 'rejected';

    final borderColor = isApproved
        ? const Color(0xFF86EFAC)
        : (isRejected
            ? const Color(0xFFFCA5A5)
            : (isUploaded ? const Color(0xFF93C5FD) : const Color(0xFFE0E5EB)));

    final iconBg = isApproved
        ? const Color(0xFFDCFCE7)
        : (isRejected
            ? const Color(0xFFFEE2E2)
            : (isUploaded ? const Color(0xFFDBEAFE) : const Color(0xFFF1F4F7)));

    final iconData = isApproved
        ? Icons.verified
        : (isRejected
            ? Icons.error_outline
            : (isUploaded ? Icons.hourglass_top : Icons.upload_file));

    final iconColor = isApproved
        ? AppColors.green
        : (isRejected
            ? const Color(0xFFDC2626)
            : (isUploaded ? const Color(0xFF2563EB) : AppColors.navy));

    final badgeText = isApproved
        ? 'Verified'
        : (isRejected
            ? (strings.isUrdu
                ? 'مسترد · دوبارہ اپلوڈ کریں'
                : 'Rejected · Re-upload')
            : (isUploaded
                ? (strings.isUrdu ? 'جائزہ جاری ہے' : 'Under Review')
                : (strings.isUrdu ? 'جمع نہیں کیا گیا' : 'Not Submitted')));

    final badgeBg = isApproved
        ? const Color(0xFFE7F5EC)
        : (isRejected
            ? const Color(0xFFFEE2E2)
            : (isUploaded ? const Color(0xFFDBEAFE) : const Color(0xFFF0F2F5)));

    final badgeTextColor = isApproved
        ? AppColors.green
        : (isRejected
            ? const Color(0xFFDC2626)
            : (isUploaded ? const Color(0xFF1D4ED8) : Colors.blueGrey));

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: (isUploading || isApproved) ? null : onUpload,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isUploading
                  ? const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.green,
                      ),
                    )
                  : Icon(
                      iconData,
                      color: iconColor,
                      size: 20,
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF263445),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
                ),
                if (isRejected &&
                    rejectReason != null &&
                    rejectReason!.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Reason: ${rejectReason!.trim()}',
                    style: const TextStyle(
                      color: Color(0xFFDC2626),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ] else if (subtitleDetail != null) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.attach_file,
                        size: 11,
                        color: AppColors.green,
                      ),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          subtitleDetail!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.green,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: (isUploading || isApproved) ? null : onUpload,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: badgeTextColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
