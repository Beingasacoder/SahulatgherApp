import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/verification_repository.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';

class _CertUploadingIdsNotifier extends AutoDisposeNotifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void addId(String id) => state = {...state, id};
  void removeId(String id) => state = state.where((e) => e != id).toSet();
}

final _certUploadingIdsProvider =
    NotifierProvider.autoDispose<_CertUploadingIdsNotifier, Set<String>>(
  _CertUploadingIdsNotifier.new,
);

class WorkerSkillCertificationScreen extends ConsumerStatefulWidget {
  const WorkerSkillCertificationScreen({super.key});

  @override
  ConsumerState<WorkerSkillCertificationScreen> createState() =>
      _WorkerSkillCertificationScreenState();
}

class _WorkerSkillCertificationScreenState
    extends ConsumerState<WorkerSkillCertificationScreen> {
  final List<Map<String, dynamic>> _skills = const [
    {
      'id': 'skill_electricianLicense',
      'title': 'Electrician License / Diploma',
      'urduTitle': 'بجلی کا سرکاری لائسنس یا ٹیکنیکل ڈپلومہ',
      'subtitle': 'Punjab Board / TEVTA / NAVTTC or recognized board',
      'urduSubtitle': 'پنجاب بورڈ، ٹیوٹا یا تسلیم شدہ ادارے کا سرٹیفکیٹ',
      'icon': Icons.verified_user_outlined,
    },
    {
      'id': 'skill_experienceLetter',
      'title': 'Work Experience Letter',
      'urduTitle': 'کام کا تجربہ کار لیٹر',
      'subtitle': 'From contractor, company or registered workshop',
      'urduSubtitle': 'کسی ٹھیکیدار، کمپنی یا رجسٹرڈ ورکشاپ کا لیٹر',
      'icon': Icons.business_center_outlined,
    },
    {
      'id': 'skill_trainingCertificate',
      'title': 'Vocational Training Certificate',
      'urduTitle': 'پیشہ ورانہ ٹریننگ سرٹیفکیٹ',
      'subtitle': 'Short courses, safety certification or apprenticeship',
      'urduSubtitle': 'شارٹ کورسز، حفاظتی تربیت یا اپرنٹس شپ',
      'icon': Icons.school_outlined,
    },
  ];

  Future<void> _uploadSkillDoc(String docId, String label) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    final isUrdu = ref.read(appStringsProvider).isUrdu;
    final file = await ImagePickerHelper.pickAndConfirmDocument(
      context,
      title: label,
      isUrdu: isUrdu,
    );
    if (file == null) return;

    ref.read(_certUploadingIdsProvider.notifier).addId(docId);

    try {
      final repo = ref.read(verificationRepositoryProvider);
      await repo.uploadDocument(
        uid: user.uid,
        docId: docId,
        file: File(file.path),
        label: label,
      );

      if (mounted) {
        final strings = ref.read(appStringsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.isUrdu
                  ? '$label کامیابی سے اپلوڈ ہو گیا!'
                  : '$label uploaded successfully!',
            ),
            backgroundColor: AppColors.green,
          ),
        );
      }
    } on VerificationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'Document is locked or cannot be modified.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_certUploadingIdsProvider.notifier).removeId(docId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final docs = ref.watch(workerDocumentsStreamProvider).value ?? {};

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Dark Navy Header
            Container(
              width: double.infinity,
              color: AppColors.splashBackground,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 22,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          isUrdu ? 'مہارت کی تصدیق' : 'Skill Certification',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.all(horizontalPadding),
                    children: [
                      // Info Banner
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFF2563EB),
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isUrdu
                                    ? 'مہارت کا کوئی بھی ایک سرٹیفکیٹ یا تجربہ لیٹر اپلوڈ کرنے سے آپ کی پروفائل پر "تصدیق شدہ ہنر" کا بیج لگ جائے گا۔'
                                    : 'Uploading any one of these skill certificates will add a "Skill Verified" badge to your worker profile.',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF1E40AF),
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      Text(
                        isUrdu ? 'دستیاب سرٹیفکیٹس' : 'Available Certificates',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),

                      const SizedBox(height: 12),

                      ..._skills.map((spec) {
                        final id = spec['id'] as String;
                        final title = isUrdu ? spec['urduTitle'] : spec['title'];
                        final subtitle = isUrdu ? spec['urduSubtitle'] : spec['subtitle'];
                        final icon = spec['icon'] as IconData;
                        final isUploading =
                            ref.watch(_certUploadingIdsProvider).contains(id);

                        final doc = docs[id];
                        final docUrl = (doc?['url'] ??
                                doc?['fileUrl'] ??
                                doc?['imageUrl'] ??
                                '')
                            .toString()
                            .trim();
                        final hasImage = docUrl.startsWith('http');
                        final status = doc?['status'] as String? ?? 'none';
                        final isApproved = status == 'approved';
                        final isRejected = status == 'rejected';
                        final isUploaded = status == 'uploaded';
                        final rejectReason = doc?['rejectReason'] as String?;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isApproved
                                  ? const Color(0xFF86EFAC)
                                  : isRejected
                                      ? const Color(0xFFFECACA)
                                      : isUploaded
                                          ? const Color(0xFFFED7AA)
                                          : const Color(0xFFE2E8F0),
                              width: isApproved || isRejected || isUploaded ? 1.4 : 1.0,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x06000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  InkWell(
                                    onTap: hasImage
                                        ? () => showDialog(
                                              context: context,
                                              builder: (ctx) => Dialog(
                                                backgroundColor: Colors.black87,
                                                insetPadding:
                                                    const EdgeInsets.all(16),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Align(
                                                      alignment:
                                                          Alignment.centerRight,
                                                      child: IconButton(
                                                        icon: const Icon(
                                                          Icons.close,
                                                          color: Colors.white,
                                                        ),
                                                        onPressed: () =>
                                                            Navigator.pop(ctx),
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: InteractiveViewer(
                                                        minScale: 0.5,
                                                        maxScale: 4.0,
                                                        child: Image.network(
                                                          docUrl,
                                                          fit: BoxFit.contain,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                  ],
                                                ),
                                              ),
                                            )
                                        : null,
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 48,
                                      height: 48,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        color: isApproved
                                            ? const Color(0xFFDCFCE7)
                                            : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isApproved
                                              ? const Color(0xFF86EFAC)
                                              : (isRejected
                                                  ? const Color(0xFFFCA5A5)
                                                  : const Color(0xFFE2E8F0)),
                                        ),
                                      ),
                                      child: hasImage
                                          ? Image.network(
                                              docUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Icon(
                                                isApproved
                                                    ? Icons.verified_rounded
                                                    : icon,
                                                color: isApproved
                                                    ? const Color(0xFF16A34A)
                                                    : AppColors.navy,
                                                size: 22,
                                              ),
                                            )
                                          : Icon(
                                              isApproved
                                                  ? Icons.verified_rounded
                                                  : icon,
                                              color: isApproved
                                                  ? const Color(0xFF16A34A)
                                                  : AppColors.navy,
                                              size: 22,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.navy,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          subtitle,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Status / Action
                                  if (isUploading)
                                    const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.navy,
                                      ),
                                    )
                                  else if (isApproved)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCFCE7),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            size: 14,
                                            color: Color(0xFF16A34A),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            isUrdu ? 'تصدیق شدہ' : 'Verified',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF16A34A),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else if (isUploaded)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.hourglass_top_rounded,
                                            size: 14,
                                            color: Color(0xFFD97706),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            isUrdu ? 'زیر جائزہ' : 'Under Review',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFFD97706),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    InkWell(
                                      onTap: () => _uploadSkillDoc(id, title),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isRejected
                                              ? const Color(0xFFDC2626)
                                              : AppColors.orange,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isRejected
                                                  ? Icons.refresh_rounded
                                                  : Icons.upload_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              isRejected
                                                  ? (isUrdu ? 'دوبارہ اپلوڈ' : 'Re-upload')
                                                  : (isUrdu ? 'اپلوڈ' : 'Upload'),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              // Rejection Reason Banner if rejected
                              if (isRejected && rejectReason != null) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFFECACA)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        size: 14,
                                        color: Color(0xFFDC2626),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          rejectReason,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Color(0xFFB91C1C),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
