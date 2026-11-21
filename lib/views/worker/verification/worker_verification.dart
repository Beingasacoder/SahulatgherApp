import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class WorkerVerificationStatusScreen extends ConsumerStatefulWidget {
  const WorkerVerificationStatusScreen({super.key});

  @override
  ConsumerState<WorkerVerificationStatusScreen> createState() =>
      _WorkerVerificationStatusScreenState();
}

class _WorkerVerificationStatusScreenState
    extends ConsumerState<WorkerVerificationStatusScreen> {
  final Map<String, String> _uploadedDocUrls = {};
  final Set<String> _uploadingDocIds = {};
  bool _isSubmitting = false;
  bool _initialized = false;

  void _syncExistingDocuments(WorkerModel? worker) {
    if (_initialized || worker == null) return;
    _initialized = true;

    if (worker.verificationDocuments != null) {
      worker.verificationDocuments!.forEach((k, v) {
        if (v != null && v.toString().isNotEmpty) {
          _uploadedDocUrls[k.toString()] = v.toString();
        }
      });
    }

    if (worker.cnicUrl != null &&
        worker.cnicUrl!.isNotEmpty &&
        !_uploadedDocUrls.containsKey('cnic_front')) {
      _uploadedDocUrls['cnic_front'] = worker.cnicUrl!;
    }

    if (worker.certificateUrl != null &&
        worker.certificateUrl!.isNotEmpty &&
        !_uploadedDocUrls.containsKey('trade_certificate')) {
      _uploadedDocUrls['trade_certificate'] = worker.certificateUrl!;
    }
  }

  Future<void> _pickAndUploadDocument(
    String docId,
    String docTitle,
  ) async {
    final user = ref.read(firebaseUserProvider).value ??
        ref.read(authServiceProvider).currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in to upload documents.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final File? file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file == null) return;

    setState(() {
      _uploadingDocIds.add(docId);
    });

    try {
      final storageService = ref.read(storageServiceProvider);
      final downloadUrl = await storageService.uploadWorkerDocument(
        workerId: user.uid,
        documentType: docId,
        file: file,
      );

      setState(() {
        _uploadedDocUrls[docId] = downloadUrl;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$docTitle uploaded successfully!'),
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint('Worker document upload error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to upload $docTitle. Please try again.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _uploadingDocIds.remove(docId);
        });
      }
    }
  }

  Future<void> _submitForVerification() async {
    final user = ref.read(firebaseUserProvider).value ??
        ref.read(authServiceProvider).currentUser;
    if (user == null) return;

    if (_uploadedDocUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload at least CNIC front and back documents.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final workerService = ref.read(workerServiceProvider);
      await workerService.submitVerificationDocuments(
        uid: user.uid,
        documents: _uploadedDocUrls,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Documents submitted successfully! Your account is now Under Review.',
          ),
          backgroundColor: AppColors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      debugPrint('Submit verification error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Submission failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _previewDocument(String title, String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: AppColors.splashBackground,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, color: Colors.white, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 380),
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (c, child, progress) {
                    if (progress == null) return child;
                    return const SizedBox(
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.navy),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 200,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_rounded,
                        size: 48,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final worker = ref.watch(currentWorkerProfileProvider).value;

    _syncExistingDocuments(worker);

    final status = worker?.verificationStatus.toLowerCase() ?? 'unverified';
    final isVerified = status == 'verified';
    final isPending = status == 'pending' || status == 'under_review';
    final isRejected = status == 'rejected';

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    final List<Map<String, dynamic>> docSpecs = [
      {
        'id': 'cnic_front',
        'title': isUrdu ? 'قومی شناختی کارڈ (سامنے)' : 'CNIC (Front Side)',
        'subtitle': isUrdu
            ? 'اصل شناختی کارڈ کے سامنے کے رخ کی صاف تصویر'
            : 'Clear front picture of original CNIC card',
        'icon': Icons.badge_outlined,
        'required': true,
      },
      {
        'id': 'cnic_back',
        'title': isUrdu ? 'قومی شناختی کارڈ (پیچھے)' : 'CNIC (Back Side)',
        'subtitle': isUrdu
            ? 'اصل شناختی کارڈ کے پچھلے رخ کی صاف تصویر'
            : 'Clear back picture of original CNIC card',
        'icon': Icons.badge_outlined,
        'required': true,
      },
      {
        'id': 'trade_certificate',
        'title': isUrdu
            ? 'مہارت یا کریکٹر سرٹیفکیٹ'
            : 'Skill / Character Certificate',
        'subtitle': isUrdu
            ? 'تکنیکی ڈپلومہ، تجربہ کار لیٹر یا پولیس سرٹیفکیٹ'
            : 'Technical diploma, experience letter or police cert',
        'icon': Icons.card_membership_outlined,
        'required': false,
      },
      {
        'id': 'live_photo',
        'title': isUrdu
            ? 'شناختی کارڈ کے ساتھ سیلفی / تصویر'
            : 'Live Photo / Selfie with CNIC',
        'subtitle': isUrdu
            ? 'شناختی کارڈ ہاتھ میں پکڑ کر صاف سیلفی لیں'
            : 'Clear photo holding your CNIC card in hand',
        'icon': Icons.face_retouching_natural_outlined,
        'required': false,
      },
    ];

    final int uploadedCount = docSpecs
        .where((spec) => _uploadedDocUrls.containsKey(spec['id']))
        .length;
    final int totalCount = docSpecs.length;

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
                          isUrdu ? 'تصدیقی صورتحال' : 'Verification Status',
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

            // Scrollable Content
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 16,
                    ),
                    children: [
                      // Status Banner
                      _buildStatusBanner(
                        isUrdu: isUrdu,
                        isVerified: isVerified,
                        isPending: isPending,
                        isRejected: isRejected,
                        uploadedCount: uploadedCount,
                        totalCount: totalCount,
                      ),

                      const SizedBox(height: 20),

                      // Section Title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isUrdu ? 'آپ کی دستاویزات' : 'Your Documents',
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$uploadedCount/$totalCount',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Documents Cards
                      ...docSpecs.map((spec) {
                        final String id = spec['id'] as String;
                        final String title = spec['title'] as String;
                        final String subtitle = spec['subtitle'] as String;
                        final IconData icon = spec['icon'] as IconData;
                        final bool isUploading = _uploadingDocIds.contains(id);
                        final String? url = _uploadedDocUrls[id];
                        final bool hasUploaded = url != null && url.isNotEmpty;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: hasUploaded
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFFE2E8F0),
                              width: hasUploaded ? 1.4 : 1.0,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x06000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Icon or Thumbnail
                              InkWell(
                                onTap: hasUploaded
                                    ? () => _previewDocument(title, url)
                                    : null,
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: hasUploaded
                                        ? const Color(0xFFF0FDF4)
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: hasUploaded
                                          ? const Color(0xFF86EFAC)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                    image: hasUploaded
                                        ? DecorationImage(
                                            image: NetworkImage(url),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                  ),
                                  child: !hasUploaded
                                      ? Icon(
                                          icon,
                                          color: AppColors.navy,
                                          size: 24,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Title & Subtitle
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.navy,
                                            ),
                                          ),
                                        ),
                                        if (spec['required'] == true &&
                                            !hasUploaded)
                                          Container(
                                            margin:
                                                const EdgeInsets.only(left: 4),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEE2E2),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              isUrdu ? 'لازمی' : 'Req',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFDC2626),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF64748B),
                                        height: 1.25,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Action / Status Badge
                              if (isUploading)
                                const SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.navy,
                                  ),
                                )
                              else if (isVerified)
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
                              else if (hasUploaded)
                                InkWell(
                                  onTap: () =>
                                      _pickAndUploadDocument(id, title),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isPending
                                          ? const Color(0xFFFEF3C7)
                                          : const Color(0xFFDCFCE7),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isPending
                                            ? const Color(0xFFFDE68A)
                                            : const Color(0xFF86EFAC),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isPending
                                              ? Icons.hourglass_top_rounded
                                              : Icons.check_circle_rounded,
                                          size: 14,
                                          color: isPending
                                              ? const Color(0xFFD97706)
                                              : const Color(0xFF16A34A),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          isPending
                                              ? (isUrdu
                                                  ? 'زیر جائزہ'
                                                  : 'Under Review')
                                              : (isUrdu ? 'تبدیل' : 'Change'),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: isPending
                                                ? const Color(0xFFD97706)
                                                : const Color(0xFF16A34A),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                InkWell(
                                  onTap: () =>
                                      _pickAndUploadDocument(id, title),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.orange,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.upload_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          isUrdu ? 'اپلوڈ' : 'Upload',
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
                        );
                      }),

                      const SizedBox(height: 12),

                      // Notice Info Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: Color(0xFF475569),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isUrdu
                                    ? 'دستاویزات جمع ہونے کے بعد ایڈمن کی جانب سے 24 سے 48 گھنٹوں میں تصدیق مکمل کی جاتی ہے۔ تصدیق کے بعد پروفائل پر "CNIC Verified" بیج فعال ہو جائے گا۔'
                                    : 'Once submitted, document verification usually takes 24 to 48 hours by admin. After approval, the "CNIC Verified" badge will appear on your profile.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF475569),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Primary Bottom Action Button
                      if (isVerified)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(Icons.check_circle_outline_rounded),
                            label: Text(
                              isUrdu
                                  ? 'ڈیش بورڈ پر واپس جائیں'
                                  : 'Back to Dashboard',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        )
                      else if (isPending)
                        Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: () => Navigator.maybePop(context),
                                icon: const Icon(Icons.arrow_back_rounded),
                                label: Text(
                                  isUrdu
                                      ? 'ڈیش بورڈ پر واپس جائیں'
                                      : 'Back to Dashboard',
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.splashBackground,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _isSubmitting
                                  ? null
                                  : _submitForVerification,
                              icon: const Icon(
                                Icons.refresh_rounded,
                                size: 16,
                                color: AppColors.orange,
                              ),
                              label: Text(
                                isUrdu
                                    ? 'دستاویزات اپڈیٹ کر کے دوبارہ جمع کریں'
                                    : 'Update & Re-submit Documents',
                                style: const TextStyle(
                                  color: AppColors.orange,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: (_isSubmitting || uploadedCount == 0)
                                ? null
                                : _submitForVerification,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                                  const Color(0xFFCBD5E1),
                              disabledForegroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    isUrdu
                                        ? 'تصدیق کے لیے جمع کروائیں'
                                        : 'Submit for Verification',
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),

                      const SizedBox(height: 24),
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

  Widget _buildStatusBanner({
    required bool isUrdu,
    required bool isVerified,
    required bool isPending,
    required bool isRejected,
    required int uploadedCount,
    required int totalCount,
  }) {
    if (isVerified) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF86EFAC)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified_rounded,
                color: Color(0xFF15803D),
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu
                        ? 'اکاؤنٹ تصدیق شدہ ہے (CNIC Verified)'
                        : 'Account Verified (CNIC Verified)',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF15803D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isUrdu
                        ? 'مبارک ہو! آپ کا قومی شناختی کارڈ اور دستاویزات تصدیق شدہ ہیں۔ اب آپ تمام کسٹمرز کو نظر آئیں گے۔'
                        : 'Congratulations! Your CNIC and verification documents are verified by admin.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF166534),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (isPending) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFED7AA)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFFEDD5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.hourglass_top_rounded,
                color: Color(0xFFC2410C),
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu
                        ? 'تصدیق زیر التواء ہے (Under Review)'
                        : 'Verification Under Review',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFC2410C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isUrdu
                        ? 'آپ کی دستاویزات موصول ہو چکی ہیں اور ایڈمن کی تصدیق کے لیے زیر جائزہ ہیں۔ ایڈمن کے منظور کرتے ہی اسٹیٹس Verified ہو جائے گا۔'
                        : 'Your documents have been submitted and are under review by our admin. Once approved, your status will become Verified.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF9A3412),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (isRejected) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cancel_rounded,
                color: Color(0xFFDC2626),
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu
                        ? 'تصدیق مسترد ہو گئی (Rejected)'
                        : 'Verification Rejected',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isUrdu
                        ? 'دستاویزات واضح نہیں تھیں۔ براہ کرم صاف اور درست دستاویزات دوبارہ اپلوڈ کر کے جمع کروائیں۔'
                        : 'Your documents could not be verified. Please re-upload clear photos and submit again.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF991B1B),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Default Unverified / Upload required state
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFDBEAFE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: Color(0xFF1D4ED8),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUrdu
                          ? 'اکاؤنٹ تصدیق کروائیں ($uploadedCount/$totalCount مکمل)'
                          : 'Verify Your Account ($uploadedCount/$totalCount Complete)',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isUrdu
                          ? 'گاہکوں کا اعتماد جیتنے کے لیے اصل دستاویزات اپلوڈ کریں۔'
                          : 'Upload required documents to get the CNIC Verified badge.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: totalCount > 0 ? (uploadedCount / totalCount) : 0,
              minHeight: 6,
              backgroundColor: const Color(0xFFDBEAFE),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.green),
            ),
          ),
        ],
      ),
    );
  }
}
