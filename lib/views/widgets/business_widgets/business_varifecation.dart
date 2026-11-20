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
  final bool isUploaded;
  final String? subtitleDetail;
  final bool isUploading;
  final VoidCallback onUpload;

  const VerificationDocumentCard({
    super.key,
    required this.title,
    required this.description,
    required this.isUploaded,
    this.subtitleDetail,
    this.isUploading = false,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isUploaded ? const Color(0xFF86EFAC) : const Color(0xFFE0E5EB),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: isUploading ? null : onUpload,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isUploaded
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFF1F4F7),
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
                      isUploaded ? Icons.check_circle : Icons.upload_file,
                      color: isUploaded ? AppColors.green : AppColors.navy,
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
                if (subtitleDetail != null) ...[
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
            onTap: isUploading ? null : onUpload,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: isUploaded
                    ? const Color(0xFFE7F5EC)
                    : const Color(0xFFF0F2F5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isUploaded ? strings.uploaded : strings.notUploaded,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: isUploaded ? AppColors.green : Colors.blueGrey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
