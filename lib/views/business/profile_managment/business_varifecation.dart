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
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/views/widgets/business_widgets/business_varifecation.dart';

class BusinessVerificationScreen extends ConsumerStatefulWidget {
  const BusinessVerificationScreen({super.key});

  @override
  ConsumerState<BusinessVerificationScreen> createState() =>
      _BusinessVerificationScreenState();
}

class _BusinessVerificationScreenState
    extends ConsumerState<BusinessVerificationScreen> {
  final Map<String, File> _localFiles = {};
  final Set<String> _uploadingDocIds = {};
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Prefill from Firestore if existing documents were uploaded earlier
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(currentBusinessProfileProvider).value;
      final existingDocs = profile?['verificationDocuments'];
      if (existingDocs is Map) {
        final Map<String, String> existingMap = {};
        existingDocs.forEach((k, v) {
          existingMap[k.toString()] = v.toString();
        });
        ref.read(businessVerificationProvider.notifier).state = {
          ...ref.read(businessVerificationProvider),
          ...existingMap,
        };
      }
    });
  }

  Future<void> _pickDocument(
    BusinessVerificationDocument document,
  ) async {
    final strings = ref.read(appStringsProvider);
    final docTitle = strings.isUrdu
        ? (document.urduTitle ?? document.title)
        : document.title;

    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file == null) return;

    final fileName = file.path.split(Platform.pathSeparator).last;

    setState(() {
      _localFiles[document.id] = file;
      _uploadingDocIds.add(document.id);
    });

    ref.read(businessVerificationFilesProvider.notifier).update((state) {
      return {...state, document.id: file};
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      final uid = user?.uid ?? 'guest_business';
      final storageService = ref.read(storageServiceProvider);

      // Upload directly to Cloudinary with SahulatGher preset
      final downloadUrl = await storageService.uploadBusinessDocument(
        businessId: uid,
        documentType: document.id,
        file: file,
      );

      ref.read(businessVerificationProvider.notifier).update((state) {
        return {...state, document.id: downloadUrl};
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? '$docTitle کلاؤڈ نری پر کامیابی سے محفوظ ہو گئی!'
                : '$docTitle uploaded to Cloudinary successfully!',
          ),
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (storageError) {
      debugPrint('Cloudinary upload error for ${document.id}: $storageError');
      ref.read(businessVerificationProvider.notifier).update((state) {
        return {...state, document.id: fileName};
      });
    } finally {
      if (mounted) {
        setState(() => _uploadingDocIds.remove(document.id));
      }
    }
  }

  Future<void> _submitVerification() async {
    final strings = ref.read(appStringsProvider);
    final uploadedDocuments = ref.read(businessVerificationProvider);

    if (uploadedDocuments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'براہ کرم تصدیق کے لیے کم از کم ایک دستاویز منتخب کریں۔'
                : 'Please select at least one document for verification.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? 'guest_business';

    final storageService = ref.read(storageServiceProvider);
    final businessService = ref.read(businessServiceProvider);

    final Map<String, String> finalUrls = {...uploadedDocuments};

    try {
      // 1. Upload newly picked local files to Cloudinary (if not already uploaded)
      for (final entry in _localFiles.entries) {
        final docId = entry.key;
        final file = entry.value;

        if (finalUrls[docId] == null || !finalUrls[docId]!.startsWith('http')) {
          setState(() => _uploadingDocIds.add(docId));

          try {
            final downloadUrl = await storageService.uploadBusinessDocument(
              businessId: uid,
              documentType: docId,
              file: file,
            );
            finalUrls[docId] = downloadUrl;
          } catch (storageError) {
            debugPrint('Cloudinary upload error for $docId: $storageError');
          } finally {
            if (mounted) {
              setState(() => _uploadingDocIds.remove(docId));
            }
          }
        }
      }

      // 2. Save document URLs and verification status into Firestore
      if (user != null) {
        await businessService.saveBusinessVerificationDocuments(
          businessId: uid,
          documentUrls: finalUrls,
        );
      }

      // 3. Update Riverpod state
      ref.read(businessVerificationProvider.notifier).state = finalUrls;
      ref.read(businessVerificationSubmittedProvider.notifier).state = true;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'تمام دستاویزات کامیابی سے اپلوڈ ہو گئیں اور تصدیق کے لیے بیک اینڈ میں محفوظ ہو گئیں!'
                : 'All documents uploaded successfully and saved to backend for review!',
          ),
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      // Return to Profile / Dashboard
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Error saving verification: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'تصدیق محفوظ کرتے وقت خرابی: $e'
                : 'Error saving verification: $e',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uploadedDocuments = ref.watch(businessVerificationProvider);
    final strings = ref.watch(appStringsProvider);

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
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                      vertical: 12,
                    ),
                    children: [
                      const SizedBox(height: 20),

                      const VerificationInfoBanner(),

                      const SizedBox(height: 14),

                      ...BusinessVerificationData.documents.map((document) {
                        final isUploaded = uploadedDocuments.containsKey(
                          document.id,
                        );
                        final docTitle = strings.isUrdu
                            ? (document.urduTitle ?? document.title)
                            : document.title;
                        final docDesc = strings.isUrdu
                            ? (document.urduDescription ?? document.description)
                            : document.description;

                        final localFile = _localFiles[document.id];
                        final remoteUrl = uploadedDocuments[document.id];
                        String? subtitleDetail;

                        if (localFile != null) {
                          subtitleDetail =
                              localFile.path.split(Platform.pathSeparator).last;
                        } else if (remoteUrl != null) {
                          subtitleDetail = remoteUrl.startsWith('http')
                              ? (strings.isUrdu
                                  ? 'تصدیقی فائل موجود ہے'
                                  : 'Verified File Attached')
                              : remoteUrl;
                        }

                        final isUploadingThis =
                            _uploadingDocIds.contains(document.id);

                        return VerificationDocumentCard(
                          title: docTitle,
                          description: docDesc,
                          isUploaded: isUploaded,
                          subtitleDetail: subtitleDetail,
                          isUploading: isUploadingThis,
                          onUpload: () => _pickDocument(document),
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
                      onPressed: _isSubmitting ? null : _submitVerification,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              strings.submitForReview,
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
