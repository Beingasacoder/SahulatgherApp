import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/Business%20Screens/profile_managment/Profile%20&%20Settings.dart';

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
            onTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const BusinessProfileSettingsScreen(),
              ),
            ),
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
  final VoidCallback onUpload;

  const VerificationDocumentCard({
    super.key,
    required this.title,
    required this.description,
    required this.isUploaded,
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
          color: const Color(0xFFE0E5EB),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onUpload,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F4F7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isUploaded ? Icons.check : Icons.upload_file,
                color: isUploaded ? AppColors.green : AppColors.navy,
                size: 19,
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
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onUpload,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: isUploaded
                    ? const Color(0xFFE7F5EC)
                    : const Color(0xFFF0F2F5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isUploaded ? strings.uploaded : strings.notUploaded,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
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
