import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/worker/onboarding/worker_verification.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerVerificationHeader extends ConsumerWidget {
  final VoidCallback onBack;
  final VoidCallback onMore;

  const WorkerVerificationHeader({
    super.key,
    required this.onBack,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      color: AppColors.splashBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 22,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Expanded(
                child: Text(
                  strings.isUrdu ? 'تصدیقی صورتحال' : 'Verification Status',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                onPressed: onMore,
                icon: const Icon(
                  Icons.more_horiz,
                  color: Colors.white,
                  size: 24,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WorkerVerificationBanner extends ConsumerWidget {
  final int completedDocuments;
  final int totalDocuments;

  const WorkerVerificationBanner({
    super.key,
    required this.completedDocuments,
    required this.totalDocuments,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.isUrdu
                ? 'تصدیق کا عمل جاری ہے — $completedDocuments/$totalDocuments دستاویزات'
                : 'Verification In Progress — $completedDocuments/$totalDocuments Documents',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFFC2410C),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.isUrdu
                ? 'اپنا اکاؤنٹ فعال کرنے کے لیے باقی دستاویزات مکمل کریں۔'
                : 'Complete the remaining documents to activate your account.',
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF78350F)),
          ),
        ],
      ),
    );
  }
}

class WorkerVerificationDocumentCard extends ConsumerWidget {
  final WorkerVerificationDocument document;
  final VoidCallback? onUpload;

  const WorkerVerificationDocumentCard({
    super.key,
    required this.document,
    this.onUpload,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    final displayTitle = strings.isUrdu && document.urduTitle != null
        ? document.urduTitle!
        : document.title;
    final displayDate = strings.isUrdu && document.urduDate != null
        ? document.urduDate!
        : document.date;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayDate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildStatus(strings),
        ],
      ),
    );
  }

  Widget _buildStatus(AppStrings strings) {
    switch (document.status) {
      case VerificationStatus.pending:
        return _statusBadge(
          label: strings.pending,
          background: const Color(0xFF166534),
          foreground: Colors.white,
        );

      case VerificationStatus.underReview:
        return _statusBadge(
          label: strings.isUrdu ? 'زیر جائزہ' : 'Under Review',
          background: const Color(0xFFFFF7ED),
          foreground: const Color(0xFFEA580C),
          border: const Color(0xFFFED7AA),
        );

      case VerificationStatus.uploadRequired:
        return ElevatedButton(
          onPressed: onUpload,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            strings.isUrdu ? 'اپلوڈ' : 'Upload',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        );
    }
  }

  Widget _statusBadge({
    required String label,
    required Color background,
    required Color foreground,
    Color? border,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: border != null ? Border.all(color: border) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

class WorkerVerificationInfo extends ConsumerWidget {
  const WorkerVerificationInfo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 17, color: Color(0xFF6B7280)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              strings.isUrdu
                  ? 'دستاویزات کی تصدیق میں 2 سے 3 کاروباری دن لگ سکتے ہیں۔'
                  : 'Document verification may take 2–3 business days.',
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerDashboardButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const WorkerDashboardButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          strings.isUrdu ? 'ڈیش بورڈ پر جائیں' : 'Continue to Dashboard',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
