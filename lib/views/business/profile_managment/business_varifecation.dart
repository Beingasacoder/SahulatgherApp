import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/business/business_narifecation.dart';
import 'package:sahulatgher/models/firebase/business_models.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/business_widgets/business_varifecation.dart';

class _BusinessVerifUiState {
  final Map<String, File> localFiles;
  final Set<String> uploadingDocIds;
  final bool isSubmitting;

  const _BusinessVerifUiState({
    this.localFiles = const {},
    this.uploadingDocIds = const {},
    this.isSubmitting = false,
  });

  _BusinessVerifUiState copyWith({
    Map<String, File>? localFiles,
    Set<String>? uploadingDocIds,
    bool? isSubmitting,
  }) {
    return _BusinessVerifUiState(
      localFiles: localFiles ?? this.localFiles,
      uploadingDocIds: uploadingDocIds ?? this.uploadingDocIds,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class _BusinessVerifUiNotifier
    extends AutoDisposeNotifier<_BusinessVerifUiState> {
  @override
  _BusinessVerifUiState build() => const _BusinessVerifUiState();

  void startUpload(String docId, File file) => state = state.copyWith(
        localFiles: {...state.localFiles, docId: file},
        uploadingDocIds: {...state.uploadingDocIds, docId},
      );

  void finishUpload(String docId) => state = state.copyWith(
        uploadingDocIds:
            state.uploadingDocIds.where((id) => id != docId).toSet(),
      );

  void setSubmitting(bool value) => state = state.copyWith(isSubmitting: value);
}

final _businessVerifUiProvider = NotifierProvider.autoDispose<
    _BusinessVerifUiNotifier, _BusinessVerifUiState>(
  _BusinessVerifUiNotifier.new,
);

class BusinessVerificationScreen extends ConsumerStatefulWidget {
  const BusinessVerificationScreen({super.key});

  @override
  ConsumerState<BusinessVerificationScreen> createState() =>
      _BusinessVerificationScreenState();
}

class _BusinessVerificationScreenState
    extends ConsumerState<BusinessVerificationScreen> {
  Future<void> _pickDocument(
    BusinessVerificationDocument document,
    String uid,
  ) async {
    final strings = ref.read(appStringsProvider);
    final docTitle = strings.isUrdu
        ? (document.urduTitle ?? document.title)
        : document.title;

    final file = await ImagePickerHelper.pickAndConfirmDocument(
      context,
      title: docTitle,
      isUrdu: strings.isUrdu,
    );
    if (file == null) return;

    ref.read(_businessVerifUiProvider.notifier).startUpload(document.id, file);

    try {
      final cloudinary = ref.read(cloudinaryServiceProvider);
      final businessService = ref.read(businessServiceProvider);

      final autoSubmitted = await businessService.uploadAndSaveDocument(
        uid: uid,
        docId: document.id,
        docType: document.id,
        label: document.title,
        file: file,
        cloudinary: cloudinary,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            autoSubmitted
                ? (strings.isUrdu
                    ? '$docTitle اپلوڈ ہو گئی اور تصدیق خودکار طور پر جمع ہو گئی!'
                    : '$docTitle uploaded & verification auto-submitted!')
                : (strings.isUrdu
                    ? '$docTitle کامیابی سے اپلوڈ ہو گئی!'
                    : '$docTitle uploaded successfully!'),
          ),
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'اپلوڈ میں خرابی: $e'
                : 'Upload error: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        ref.read(_businessVerifUiProvider.notifier).finishUpload(document.id);
      }
    }
  }

  Future<void> _submitVerification(
    String uid,
    List<BusinessDocModel> docs,
  ) async {
    final strings = ref.read(appStringsProvider);
    final byId = {for (final d in docs) d.docId: d};
    final missing = BusinessService.requiredDocIds.where((id) {
      final d = byId[id];
      return d == null || (d.status != 'uploaded' && d.status != 'approved');
    }).toList();

    if (missing.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'براہ کرم تینوں لازمی دستاویزات (SECP، پتہ، اور CNIC) اپلوڈ کریں۔'
                : 'Please upload all 3 required documents (SECP, Address Proof, Contact CNIC).',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    ref.read(_businessVerifUiProvider.notifier).setSubmitting(true);
    try {
      await ref.read(businessServiceProvider).tryAutoSubmitVerification(uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'تصدیق کے لیے درخواست کامیابی سے جمع ہو گئی!'
                : 'Verification submitted for review!',
          ),
          backgroundColor: AppColors.green,
        ),
      );
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        ref.read(_businessVerifUiProvider.notifier).setSubmitting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';
    final strings = ref.watch(appStringsProvider);

    final businessAsync = ref.watch(currentBusinessModelProvider);
    final docsAsync = ref.watch(businessDocumentsStreamProvider(uid));

    final business = businessAsync.value;
    final docs = docsAsync.value ?? const <BusinessDocModel>[];
    final docById = {for (final d in docs) d.docId: d};
    final verStatus = business?.verification.status ?? 'draft';

    final isLockedApproved = verStatus == 'approved';
    final isAlreadySubmitted =
        verStatus == 'submitted' || verStatus == 'inReview';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                const VerificationHeader(),
                Expanded(
                  child: docsAsync.isLoading && docs.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.horizontalPadding(context),
                            vertical: 12,
                          ),
                          children: [
                            const SizedBox(height: 12),
                            if (verStatus == 'rejected' &&
                                (business?.verification.rejectReason ?? '')
                                    .isNotEmpty) ...[
                              Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                      color: const Color(0xFFFCA5A5)),
                                ),
                                child: Text(
                                  strings.isUrdu
                                      ? 'تصدیق مسترد: ${business!.verification.rejectReason}'
                                      : 'Verification Rejected: ${business!.verification.rejectReason}',
                                  style: const TextStyle(
                                    color: Color(0xFFDC2626),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            const VerificationInfoBanner(),
                            const SizedBox(height: 14),
                            ...BusinessVerificationData.documents
                                .map((document) {
                              final docModel = docById[document.id];
                              final docStatus = docModel?.status ?? 'none';

                              final docTitle = strings.isUrdu
                                  ? (document.urduTitle ?? document.title)
                                  : document.title;
                              final docDesc = strings.isUrdu
                                  ? (document.urduDescription ??
                                      document.description)
                                  : document.description;

                              final uiState =
                                  ref.watch(_businessVerifUiProvider);
                              final localFile = uiState.localFiles[document.id];
                              String? subtitleDetail;
                              if (localFile != null) {
                                subtitleDetail = localFile.path
                                    .split(Platform.pathSeparator)
                                    .last;
                              } else if (docModel != null &&
                                  docModel.url.startsWith('http')) {
                                subtitleDetail = 'v${docModel.version}';
                              }

                              final isUploadingThis = ref
                                  .watch(_businessVerifUiProvider)
                                  .uploadingDocIds
                                  .contains(document.id);

                              return VerificationDocumentCard(
                                title: docTitle,
                                description: docDesc,
                                docStatus: docStatus,
                                rejectReason: docModel?.rejectReason,
                                subtitleDetail: subtitleDetail,
                                isUploading: isUploadingThis,
                                onUpload: uid.isEmpty
                                    ? null
                                    : () => _pickDocument(document, uid),
                              );
                            }),
                          ],
                        ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.horizontalPadding(context),
                    vertical: 10,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed:
                          (ref.watch(_businessVerifUiProvider).isSubmitting ||
                                  isLockedApproved ||
                                  isAlreadySubmitted ||
                                  uid.isEmpty)
                              ? null
                              : () => _submitVerification(uid, docs),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: ref.watch(_businessVerifUiProvider).isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isLockedApproved
                                  ? 'Verified'
                                  : (isAlreadySubmitted
                                      ? (strings.isUrdu
                                          ? 'جائزہ جاری ہے'
                                          : 'Under Review')
                                      : strings.submitForReview),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
