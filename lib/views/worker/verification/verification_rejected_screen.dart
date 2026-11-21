import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/verification_repository.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';

class WorkerVerificationRejectedScreen extends ConsumerStatefulWidget {
  const WorkerVerificationRejectedScreen({super.key});

  @override
  ConsumerState<WorkerVerificationRejectedScreen> createState() =>
      _WorkerVerificationRejectedScreenState();
}

class _WorkerVerificationRejectedScreenState
    extends ConsumerState<WorkerVerificationRejectedScreen> {
  final Set<String> _uploadingIds = {};

  Future<void> _reuploadDocument(String docId, String title) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;

    File? file;
    if (docId == 'selfie') {
      // Selfie MUST be taken with camera only
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      );
      if (picked != null) {
        file = File(picked.path);
      }
    } else {
      final picked = await ImagePickerHelper.pickImageWithDialog(context);
      if (picked != null) {
        file = File(picked.path);
      }
    }

    if (file == null) return;

    setState(() => _uploadingIds.add(docId));

    try {
      final repo = ref.read(verificationRepositoryProvider);
      await repo.uploadDocument(
        uid: user.uid,
        docId: docId,
        file: file,
        label: title,
      );

      if (mounted) {
        final strings = ref.read(appStringsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.isUrdu
                  ? '$title کامیابی سے دوبارہ اپلوڈ ہو گیا۔'
                  : '$title re-uploaded successfully.',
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
        setState(() => _uploadingIds.remove(docId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final verifState = ref.watch(workerVerificationStateProvider).value ??
        const WorkerVerificationState();
    final docs = ref.watch(workerDocumentsStreamProvider).value ?? {};

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    final overallRejectReason = verifState.rejectReason ??
        (isUrdu
            ? 'کچھ دستاویزات کے معیار اور کوالٹی کی وجہ سے تصدیق مسترد ہوئی ہے۔ براہ کرم نیچے دی گئی دستاویزات کو دوبارہ اپلوڈ کریں۔'
            : 'Some documents could not be verified due to quality or clarity issues. Please re-upload the requested documents below.');

    // Separate documents by status
    final rejectedDocs = <MapEntry<String, Map<String, dynamic>>>[];
    final approvedDocs = <MapEntry<String, Map<String, dynamic>>>[];

    docs.forEach((key, value) {
      final s = value['status'];
      if (s == 'rejected') {
        rejectedDocs.add(MapEntry(key, value));
      } else if (s == 'approved') {
        approvedDocs.add(MapEntry(key, value));
      }
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              color: const Color(0xFF991B1B), // Crimson Red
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
                          isUrdu ? 'تصدیق مسترد ہو گئی' : 'Verification Rejected',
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
                      // Rejection Alert Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFECACA), width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.error_rounded,
                                  color: Color(0xFFDC2626),
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isUrdu ? 'ایڈمن کی رائے / وجہ' : 'Rejection Reason from Admin',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF991B1B),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              overallRejectReason,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7F1D1D),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Section: Rejected Documents (Action Required)
                      Text(
                        isUrdu ? 'دوبارہ اپلوڈ درکار ہے' : 'Documents Requiring Re-upload',
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 10),

                      if (rejectedDocs.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Center(
                            child: Text(
                              isUrdu
                                  ? 'تمام مسترد شدہ دستاویزات دوبارہ اپلوڈ ہو چکی ہیں۔ تصدیق دوبارہ جائزے میں ہے۔'
                                  : 'All rejected documents have been re-uploaded and submitted for review.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF15803D),
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                      else
                        ...rejectedDocs.map((entry) {
                          final docId = entry.key;
                          final data = entry.value;
                          final label = (data['label'] as String?) ?? docId;
                          final specificReason = data['rejectReason'] as String?;
                          final isUploading = _uploadingIds.contains(docId);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFCA5A5)),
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
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEE2E2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.description_outlined,
                                        color: Color(0xFFDC2626),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            label,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              color: AppColors.navy,
                                            ),
                                          ),
                                          if (specificReason != null) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              specificReason,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFFDC2626),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Re-upload Button
                                    if (isUploading)
                                      const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFFDC2626),
                                        ),
                                      )
                                    else
                                      InkWell(
                                        onTap: () => _reuploadDocument(docId, label),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDC2626),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.refresh_rounded,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                isUrdu ? 'دوبارہ اپلوڈ' : 'Re-upload',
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
                              ],
                            ),
                          );
                        }),

                      const SizedBox(height: 20),

                      // Section: Approved Documents (Locked / Verified)
                      if (approvedDocs.isNotEmpty) ...[
                        Text(
                          isUrdu ? 'تصدیق شدہ دستاویزات (محفوظ)' : 'Verified Documents (Locked)',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 10),

                        ...approvedDocs.map((entry) {
                          final docId = entry.key;
                          final data = entry.value;
                          final label = (data['label'] as String?) ?? docId;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF86EFAC)),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF16A34A),
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    label,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF14532D),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    isUrdu ? 'تصدیق شدہ' : 'Verified',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF16A34A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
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
