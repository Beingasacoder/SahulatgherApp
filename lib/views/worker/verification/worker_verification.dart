import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/verification_repository.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/views/worker/verification/certificate_upload_screen.dart';
import 'package:sahulatgher/views/worker/verification/verification_rejected_screen.dart';

class _WorkerVerifUploadingNotifier extends AutoDisposeNotifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void addId(String id) => state = {...state, id};
  void removeId(String id) => state = state.where((e) => e != id).toSet();
}

final _workerVerifUploadingProvider =
    NotifierProvider.autoDispose<_WorkerVerifUploadingNotifier, Set<String>>(
  _WorkerVerifUploadingNotifier.new,
);

class WorkerVerificationStatusScreen extends ConsumerStatefulWidget {
  const WorkerVerificationStatusScreen({super.key});

  @override
  ConsumerState<WorkerVerificationStatusScreen> createState() =>
      _WorkerVerificationStatusScreenState();
}

class _WorkerVerificationStatusScreenState
    extends ConsumerState<WorkerVerificationStatusScreen> {
  void _navigateToDashboard() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.workerMainShell,
        (route) => false,
      );
    }
  }

  void _openSkillCertification() {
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

    final userProfile = ref.read(currentUserProfileProvider).value;
    final worker = ref.read(currentWorkerProfileProvider).value;
    if (isAccountSuspended(
      userStatus: userProfile?.status,
      workerStatus: worker?.status,
    )) {
      final isUrdu = ref.read(appStringsProvider).isUrdu;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'آپ کا اکاؤنٹ مستقل طور پر معطل ہے۔ آپ دستاویزات اپلوڈ نہیں کر سکتے۔'
                : 'Your account is permanently suspended. Document upload is disabled.',
          ),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WorkerSkillCertificationScreen(),
      ),
    );
  }

  Future<void> _pickAndUploadDocument(
    String slotKey,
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

    final userProfile = ref.read(currentUserProfileProvider).value;
    final worker = ref.read(currentWorkerProfileProvider).value;
    if (isAccountSuspended(
      userStatus: userProfile?.status,
      workerStatus: worker?.status,
    )) {
      final isUrdu = ref.read(appStringsProvider).isUrdu;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'آپ کا اکاؤنٹ مستقل طور پر معطل ہے۔ آپ دستاویزات اپلوڈ نہیں کر سکتے۔'
                : 'Your account is permanently suspended. Document upload is disabled.',
          ),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
      return;
    }

    // Special handling for Skill slot: navigate to Skill Certification screen
    if (slotKey == 'skill') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const WorkerSkillCertificationScreen(),
        ),
      );
      return;
    }

    final isUrdu = ref.read(appStringsProvider).isUrdu;
    final File? file = await ImagePickerHelper.pickAndConfirmDocument(
      context,
      title: docTitle,
      isUrdu: isUrdu,
      cameraOnly: slotKey == 'selfie',
    );

    if (file == null) return;

    ref.read(_workerVerifUploadingProvider.notifier).addId(slotKey);

    try {
      final repo = ref.read(verificationRepositoryProvider);
      await repo.uploadDocument(
        uid: user.uid,
        docId: slotKey,
        file: file,
        label: docTitle,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$docTitle uploaded successfully!'),
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } on VerificationException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(e.message ?? 'Document is locked or cannot be modified.'),
          backgroundColor: Colors.redAccent,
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
        ref.read(_workerVerifUploadingProvider.notifier).removeId(slotKey);
      }
    }
  }

  void _previewDocument(String title, String? url) {
    if (url == null || url.isEmpty) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      height: 300,
                      color: Colors.black45,
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    );
                  },
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded,
                  color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  void _contactSupport(BuildContext context, AppStrings strings) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          strings.isUrdu
              ? 'سہولت گھر ہیلپ لائن 111-724-852 پر کال کی جا رہی ہے...'
              : 'Connecting to SahulatGhar Support Helpline (+92 42 111-724-852)...',
        ),
        backgroundColor: AppColors.navy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    // Real-time Firestore streams
    final verifState = ref.watch(workerVerificationStateProvider).value ??
        const WorkerVerificationState();
    final slots = ref.watch(verificationSlotsProvider);
    final completedCount = ref.watch(completedSlotsCountProvider);
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final isUnskilled = worker != null &&
        (worker.type == 'unskilled' ||
            isHouseholdCategory(worker.primaryCategoryId));
    final totalCount = isUnskilled ? 4 : 5;

    final isVerified = verifState.isApproved;
    final isPending = verifState.isSubmittedOrInReview;
    final isRejected = verifState.isRejected;

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    // 5 slots specification
    final List<Map<String, dynamic>> slotSpecs = [
      {
        'id': 'cnicFront',
        'title': isUrdu ? 'قومی شناختی کارڈ (سامنے)' : 'CNIC (Front Side)',
        'subtitle': isUrdu
            ? 'اصل شناختی کارڈ کے سامنے کے رخ کی صاف تصویر'
            : 'Clear front picture of original CNIC card',
        'icon': Icons.badge_outlined,
        'required': true,
      },
      {
        'id': 'cnicBack',
        'title': isUrdu ? 'قومی شناختی کارڈ (پیچھے)' : 'CNIC (Back Side)',
        'subtitle': isUrdu
            ? 'اصل شناختی کارڈ کے پچھلے رخ کی صاف تصویر'
            : 'Clear back picture of original CNIC card',
        'icon': Icons.badge_outlined,
        'required': true,
      },
      {
        'id': 'policeCertificate',
        'title':
            isUrdu ? 'پولیس کریکٹر سرٹیفکیٹ' : 'Police Character Certificate',
        'subtitle': isUrdu
            ? 'تھانہ یا خدمت مرکز سے تصدیق شدہ سرٹیفکیٹ'
            : 'Certificate issued by police or Khidmat Markaz',
        'icon': Icons.local_police_outlined,
        'required': false,
      },
      {
        'id': 'selfie',
        'title': isUrdu ? 'سیلفی / تصویری تصدیق' : 'Selfie / Live Photo',
        'subtitle': isUrdu
            ? 'موبائل کیمرے سے اپنے چہرے کی لائیو تصویر لیں'
            : 'Live camera photo of your face (camera only)',
        'icon': Icons.camera_alt_outlined,
        'required': true,
      },
      if (!isUnskilled)
        {
          'id': 'skill',
          'title':
              isUrdu ? 'مہارت یا تجربہ سرٹیفکیٹ' : 'Skill / Trade Certificate',
          'subtitle': isUrdu
              ? 'لائسنس، تجربہ کار لیٹر یا ٹریننگ ڈپلومہ'
              : 'Electrician license, experience letter or diploma',
          'icon': Icons.card_membership_outlined,
          'required': false,
        },
    ];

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
                        onPressed: _navigateToDashboard,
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
                        verifState: verifState,
                        completedCount: completedCount,
                        totalCount: totalCount,
                        onContactSupport: () =>
                            _contactSupport(context, strings),
                        onOpenRejectedScreen: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const WorkerVerificationRejectedScreen(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Section Title & Progress Count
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
                              '$completedCount/$totalCount ${isUrdu ? "مکمل" : "Complete"}',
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

                      // 5 Slots List
                      ...slotSpecs.map((spec) {
                        final String id = spec['id'] as String;
                        final String title = spec['title'] as String;
                        final String subtitle = spec['subtitle'] as String;
                        final IconData icon = spec['icon'] as IconData;
                        final bool isUploading = ref
                            .watch(_workerVerifUploadingProvider)
                            .contains(id);

                        final docData = slots[id];
                        final hasDoc = docData != null;
                        final docStatus =
                            docData?['status'] as String? ?? 'none';
                        final url = docData?['url'] as String?;
                        final rejectReason =
                            docData?['rejectReason'] as String?;

                        final bool isSlotApproved = docStatus == 'approved';
                        final bool isSlotRejected = docStatus == 'rejected';
                        final bool isSlotUploaded = docStatus == 'uploaded';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSlotApproved
                                  ? const Color(0xFF86EFAC)
                                  : isSlotRejected
                                      ? const Color(0xFFFECACA)
                                      : isSlotUploaded
                                          ? const Color(0xFFFED7AA)
                                          : const Color(0xFFE2E8F0),
                              width: isSlotApproved ||
                                      isSlotRejected ||
                                      isSlotUploaded
                                  ? 1.4
                                  : 1.0,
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
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Icon / Preview thumbnail
                                  InkWell(
                                    onTap:
                                        hasDoc && url != null && url.isNotEmpty
                                            ? () => _previewDocument(title, url)
                                            : null,
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: isSlotApproved
                                            ? const Color(0xFFF0FDF4)
                                            : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isSlotApproved
                                              ? const Color(0xFF86EFAC)
                                              : const Color(0xFFE2E8F0),
                                        ),
                                        image: hasDoc &&
                                                url != null &&
                                                url.isNotEmpty
                                            ? DecorationImage(
                                                image: NetworkImage(url),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      ),
                                      child: (!hasDoc ||
                                              url == null ||
                                              url.isEmpty)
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                                !hasDoc)
                                              Container(
                                                margin: const EdgeInsets.only(
                                                    left: 4),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFFEE2E2),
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

                                  // Status Badge / Action Button
                                  if (id == 'skill')
                                    InkWell(
                                      onTap: _openSkillCertification,
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.navy,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.open_in_new_rounded,
                                              size: 15,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              isUrdu ? 'کھولیں' : 'Open',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  else if (isUploading)
                                    const SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppColors.navy,
                                      ),
                                    )
                                  else if (isSlotApproved)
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
                                  else if (isSlotUploaded)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: const Color(0xFFFDE68A)),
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
                                            isUrdu
                                                ? 'جائزہ جاری ہے'
                                                : 'Under Review',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFFD97706),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else if (isSlotRejected)
                                    InkWell(
                                      onTap: () =>
                                          _pickAndUploadDocument(id, title),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDC2626),
                                          borderRadius:
                                              BorderRadius.circular(8),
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
                                              isUrdu
                                                  ? 'دوبارہ اپلوڈ'
                                                  : 'Re-upload',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  else
                                    // Muntazir (Pending) state + Upload button
                                    InkWell(
                                      onTap: () =>
                                          _pickAndUploadDocument(id, title),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.orange,
                                          borderRadius:
                                              BorderRadius.circular(8),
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

                              // If document was specifically rejected, show reason
                              if (isSlotRejected && rejectReason != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: const Color(0xFFFECACA)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.info_outline_rounded,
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

                      const SizedBox(height: 20),

                      // Primary Bottom Action Button
                      if (isVerified)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _navigateToDashboard,
                            icon:
                                const Icon(Icons.check_circle_outline_rounded),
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
                      else if (isRejected)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const WorkerVerificationRejectedScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.error_outline_rounded),
                            label: Text(
                              isUrdu
                                  ? 'مسترد ہونے کی وجوہات دیکھیں'
                                  : 'View Rejection Details',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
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
                                onPressed: _navigateToDashboard,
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
                            if (verifState.isOver48Hours) ...[
                              const SizedBox(height: 10),
                              TextButton.icon(
                                onPressed: () =>
                                    _contactSupport(context, strings),
                                icon: const Icon(
                                  Icons.support_agent_rounded,
                                  color: AppColors.orange,
                                ),
                                label: Text(
                                  isUrdu
                                      ? 'سپورٹ سے رابطہ کریں'
                                      : 'Contact Support',
                                  style: const TextStyle(
                                    color: AppColors.orange,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        )
                      else
                        // Draft state: Info note + Continue to Dashboard button
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  isUrdu
                                      ? 'شناختی کارڈ (سامنے اور پیچھے) اور سیلفی اپلوڈ ہوتے ہی آپ کی تصدیق خودکار طریقے سے ایڈمن کو جمع ہو جائے گی۔'
                                      : 'Uploading CNIC (Front & Back) and Selfie will automatically submit your account for verification.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF475569),
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: _navigateToDashboard,
                                icon: const Icon(Icons.arrow_forward_rounded),
                                label: Text(
                                  isUrdu
                                      ? 'ڈیش بورڈ پر جائیں'
                                      : 'Continue to Dashboard',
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
                          ],
                        ),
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
    required WorkerVerificationState verifState,
    required int completedCount,
    required int totalCount,
    required VoidCallback onContactSupport,
    required VoidCallback onOpenRejectedScreen,
  }) {
    if (verifState.isApproved) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFBBF7D0)),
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
                color: Color(0xFF16A34A),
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
                        ? 'اکاؤنٹ تصدیق شدہ ہے (Verified)'
                        : 'Account Verified',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF15803D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isUrdu
                        ? 'مبارک ہو! آپ کا شناختی کارڈ اور دستاویزات تصدیق شدہ ہیں۔ اب آپ تمام کسٹمرز کو نظر آئیں گے اور بولیاں لگا سکتے ہیں۔'
                        : 'Congratulations! Your verification documents are approved by admin. You can place bids and accept bookings.',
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

    if (verifState.isSubmittedOrInReview) {
      final waitTime = verifState.formattedWaitTime(isUrdu: isUrdu);

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFED7AA)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isUrdu
                                ? 'تصدیق جاری ہے (Under Review)'
                                : 'Verification Under Review',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFC2410C),
                            ),
                          ),
                          if (waitTime.isNotEmpty)
                            Text(
                              waitTime,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFFEA580C),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isUrdu
                            ? 'آپ کی دستاویزات ایڈمن کے زیر جائزہ ہیں۔ ایڈمن کے منظور کرتے ہی آپ بولیاں لگا سکیں گے۔'
                            : 'Your documents have been submitted and are under review. You can browse jobs while waiting.',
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
            if (verifState.isOver48Hours) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDD5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.alarm_on_rounded,
                        size: 16, color: Color(0xFFC2410C)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isUrdu
                            ? '48 گھنٹے سے زیادہ وقت ہو چکا ہے۔'
                            : 'More than 48 hours have passed.',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9A3412),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onContactSupport,
                      child: Text(
                        isUrdu ? 'سپورٹ سے رابطہ کریں' : 'Contact Support',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFC2410C),
                          decoration: TextDecoration.underline,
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
    }

    if (verifState.isRejected) {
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
                    verifState.rejectReason ??
                        (isUrdu
                            ? 'دستاویزات واضح نہیں تھیں۔ وجوہات دیکھنے اور دوبارہ اپلوڈ کرنے کے لیے کلک کریں۔'
                            : 'Documents were rejected. Tap to view reason and re-upload.'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF991B1B),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: onOpenRejectedScreen,
                    child: Text(
                      isUrdu
                          ? 'تفصیلات اور دوبارہ اپلوڈ دیکھیں'
                          : 'View Details & Re-upload',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFDC2626),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Default Draft / Upload required state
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
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFDBEAFE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: Color(0xFF1D4ED8),
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isUrdu
                      ? 'تصدیق کے مراحل ($completedCount/$totalCount مکمل)'
                      : 'Verification Steps ($completedCount/$totalCount Complete)',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E40AF),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isUrdu
                ? 'بولیاں لگانے کے لیے قومی شناختی کارڈ اور سیلفی لازمی ہیں۔ پولیس سرٹیفکیٹ اور مہارت سرٹیفکیٹ سے اضافی بیج ملیں گے۔'
                : 'CNIC (Front & Back) and Selfie are required. Police certificate and Skill certificates unlock special badges.',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF1E3A8A),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
