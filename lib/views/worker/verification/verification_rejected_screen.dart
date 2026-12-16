import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/support_ticket_guard.dart';
import 'package:sahulatgher/core/services/verification_repository.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/suspension_helper.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/verification/verification_provider.dart';
import 'package:sahulatgher/views/support/support_ticket_chat_screen.dart';
import 'package:sahulatgher/views/worker/verification/certificate_upload_screen.dart';

class _WorkerRejectedUiState {
  final Set<String> uploadingIds;
  final bool sendingSupport;

  const _WorkerRejectedUiState({
    this.uploadingIds = const {},
    this.sendingSupport = false,
  });

  _WorkerRejectedUiState copyWith({
    Set<String>? uploadingIds,
    bool? sendingSupport,
  }) {
    return _WorkerRejectedUiState(
      uploadingIds: uploadingIds ?? this.uploadingIds,
      sendingSupport: sendingSupport ?? this.sendingSupport,
    );
  }
}

class _WorkerRejectedUiNotifier
    extends AutoDisposeNotifier<_WorkerRejectedUiState> {
  @override
  _WorkerRejectedUiState build() => const _WorkerRejectedUiState();

  void addUploadingId(String id) =>
      state = state.copyWith(uploadingIds: {...state.uploadingIds, id});
  void removeUploadingId(String id) => state = state.copyWith(
      uploadingIds: state.uploadingIds.where((e) => e != id).toSet());
  void setSendingSupport(bool value) =>
      state = state.copyWith(sendingSupport: value);
}

final _workerRejectedUiProvider = NotifierProvider.autoDispose<
    _WorkerRejectedUiNotifier, _WorkerRejectedUiState>(
  _WorkerRejectedUiNotifier.new,
);

class WorkerVerificationRejectedScreen extends ConsumerStatefulWidget {
  const WorkerVerificationRejectedScreen({super.key});

  @override
  ConsumerState<WorkerVerificationRejectedScreen> createState() =>
      _WorkerVerificationRejectedScreenState();
}

class _WorkerVerificationRejectedScreenState
    extends ConsumerState<WorkerVerificationRejectedScreen> {
  final TextEditingController _supportMsgController = TextEditingController();

  @override
  void dispose() {
    _supportMsgController.dispose();
    super.dispose();
  }

  Future<void> _sendSupportMessage(bool isUrdu) async {
    final text = _supportMsgController.text.trim();
    if (text.isEmpty || ref.read(_workerRejectedUiProvider).sendingSupport) {
      return;
    }
    final uid = ref.read(firebaseUserProvider).value?.uid ??
        FirebaseAuth.instance.currentUser?.uid ??
        '';
    if (uid.isEmpty) return;

    ref.read(_workerRejectedUiProvider.notifier).setSendingSupport(true);
    try {
      final allowed = await isSupportTicketGenerationAllowed(uid);
      if (!allowed) {
        if (mounted) {
          final urdu = ref.read(appStringsProvider).isUrdu;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                urdu
                    ? 'ایڈمن کی طرف سے سپورٹ ٹکٹ بنانا بند ہے۔'
                    : 'Support ticket generation is currently disabled by Admin.',
              ),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
        return;
      }
      const category = 'Verification Rejection';
      final ticketRef =
          await FirebaseFirestore.instance.collection('supportTickets').add({
        'uid': uid,
        'role': 'worker',
        'category': category,
        'description': text,
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'status': 'open',
        'hasAdminReply': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await ticketRef.collection('messages').add({
        'senderId': uid,
        'senderRole': 'worker',
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _supportMsgController.clear();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SupportTicketChatScreen(
            ticketId: ticketRef.id,
            initialCategory: category,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(_workerRejectedUiProvider.notifier).setSendingSupport(false);
      }
    }
  }

  Future<void> _reuploadDocument(String docId, String title) async {
    final user = ref.read(firebaseUserProvider).value;
    if (user == null) return;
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

    ref.read(_workerRejectedUiProvider.notifier).addUploadingId(docId);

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
            content:
                Text(e.message ?? 'Document is locked or cannot be modified.'),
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
        ref.read(_workerRejectedUiProvider.notifier).removeUploadingId(docId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final userProfile = ref.watch(currentUserProfileProvider).value;
    final workerProfile = ref.watch(currentWorkerProfileProvider).value;
    final isSuspended = isAccountSuspended(
      userStatus: userProfile?.status,
      workerStatus: workerProfile?.status,
    );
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
                          isUrdu
                              ? 'تصدیق مسترد ہو گئی'
                              : 'Verification Rejected',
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
                          border: Border.all(
                              color: const Color(0xFFFECACA), width: 1.5),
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
                                  isUrdu
                                      ? 'ایڈمن کی رائے / وجہ'
                                      : 'Rejection Reason from Admin',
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
                        isUrdu
                            ? 'دوبارہ اپلوڈ درکار ہے'
                            : 'Documents Requiring Re-upload',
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
                          final rawSpecific = data['rejectReason'] ??
                              data['rejectionReason'] ??
                              data['reason'];
                          final specificReason = (rawSpecific != null &&
                                  rawSpecific.toString().trim().isNotEmpty)
                              ? rawSpecific.toString().trim()
                              : null;
                          final isUploading = ref
                              .watch(_workerRejectedUiProvider)
                              .uploadingIds
                              .contains(docId);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFFCA5A5)),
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                        onTap: () =>
                                            _reuploadDocument(docId, label),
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
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),

                      if (!isSuspended &&
                          workerProfile?.type?.toLowerCase() != 'unskilled') ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.navy.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.card_membership_outlined,
                                  color: AppColors.navy,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isUrdu
                                          ? 'مہارت یا تجربہ سرٹیفکیٹ'
                                          : 'Skill / Trade Certificate',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isUrdu
                                          ? 'لائسنس، تجربہ کار لیٹر یا ٹریننگ ڈپلومہ دیکھیں اور اپلوڈ کریں'
                                          : 'Electrician license, work experience & vocational training',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const WorkerSkillCertificationScreen(),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.navy,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.open_in_new_rounded,
                                        size: 14,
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
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Section: Approved Documents (Locked / Verified)
                      if (approvedDocs.isNotEmpty) ...[
                        Text(
                          isUrdu
                              ? 'تصدیق شدہ دستاویزات (محفوظ)'
                              : 'Verified Documents (Locked)',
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
                              border:
                                  Border.all(color: const Color(0xFF86EFAC)),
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
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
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

                      const SizedBox(height: 24),

                      // Help & Support — Message Admin Section
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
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
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.navy.withValues(alpha: 0.08),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.support_agent_rounded,
                                    color: AppColors.navy,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    isUrdu
                                        ? 'ہیلپ اینڈ سپورٹ (ایڈمن سے بات کریں)'
                                        : 'Help & Support — Message Admin',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isUrdu
                                  ? 'اگر آپ کو تصدیق مسترد ہونے کی وجہ سمجھنے یا مدد کی ضرورت ہو تو ایڈمن کو پیغام بھیجیں۔ گفتگو آپ کے میسجز میں بھی نظر آئے گی۔'
                                  : 'Need help or clarification about this rejection? Write a message to Admin. Your conversation will also appear in Messages.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textGrey,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Builder(builder: (context) {
                              final uid = ref.watch(firebaseUserProvider).value?.uid ?? '';
                              final ticketAllowed = ref
                                      .watch(supportTicketAllowedProvider(uid))
                                      .asData
                                      ?.value ??
                                  true;
                              if (!ticketAllowed) {
                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.red.shade200),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.block,
                                          color: Colors.red.shade700, size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          isUrdu
                                              ? 'ایڈمن کی طرف سے سپورٹ ٹکٹ بنانا بند ہے۔'
                                              : 'Support ticket generation is currently disabled by Admin.',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.red.shade800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return Column(
                                children: [
                                  TextField(
                                    controller: _supportMsgController,
                                    maxLines: 3,
                                    maxLength: 500,
                                    decoration: InputDecoration(
                                      hintText: isUrdu
                                          ? 'ایڈمن کے لیے اپنا پیغام لکھیں...'
                                          : 'Write your message to Admin...',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                            color: AppColors.border),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 46,
                                    child: ElevatedButton.icon(
                                      onPressed: ref
                                              .watch(_workerRejectedUiProvider)
                                              .sendingSupport
                                          ? null
                                          : () => _sendSupportMessage(isUrdu),
                                      icon: ref
                                              .watch(_workerRejectedUiProvider)
                                              .sendingSupport
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(Icons.send_rounded,
                                              size: 18),
                                      label: Text(
                                        isUrdu
                                            ? 'ایڈمن کو بھیجیں'
                                            : 'Send to Admin',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.navy,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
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
