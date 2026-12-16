import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker/onboarding/step3.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/onboarding/step3.dart';

class _Step3UploadingNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setUploading(bool value) => state = value;
}

final _step3UploadingProvider =
    NotifierProvider.autoDispose<_Step3UploadingNotifier, bool>(
  _Step3UploadingNotifier.new,
);

class WorkerOnboardingStep3Screen extends ConsumerStatefulWidget {
  const WorkerOnboardingStep3Screen({super.key});

  @override
  ConsumerState<WorkerOnboardingStep3Screen> createState() =>
      _WorkerOnboardingStep3ScreenState();
}

class _WorkerOnboardingStep3ScreenState
    extends ConsumerState<WorkerOnboardingStep3Screen> {
  Future<void> _pickPhoto() async {
    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final worker = ref.read(currentWorkerProfileProvider).value;
    final currentPortfolio = worker?.portfolio ?? [];

    if (currentPortfolio.length >= 10) {
      if (mounted) {
        final strings = ref.read(appStringsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.isUrdu
                ? 'آپ زیادہ سے زیادہ 10 تصاویر شامل کر سکتے ہیں۔'
                : 'You can upload up to 10 photos.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
      return;
    }

    final fileObj = File(file.path);
    final sizeInBytes = await fileObj.length();
    if (sizeInBytes > 5 * 1024 * 1024) {
      if (mounted) {
        final strings = ref.read(appStringsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.isUrdu
                ? 'تصویر کا سائز 5MB سے کم ہونا چاہیے۔'
                : 'Photo size must be less than 5 MB.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
      return;
    }

    final ext = file.path.split('.').last.toLowerCase();
    if (ext != 'jpg' && ext != 'jpeg' && ext != 'png' && ext != 'webp') {
      if (mounted) {
        final strings = ref.read(appStringsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(strings.isUrdu
                ? 'صرف JPEG یا PNG فارمیٹ قابل قبول ہے۔'
                : 'Only JPEG or PNG format is supported.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
      return;
    }

    ref.read(_step3UploadingProvider.notifier).setUploading(true);
    try {
      final cloudinary = ref.read(cloudinaryServiceProvider);
      final res = await cloudinary.uploadImage(fileObj, folder: 'workers/portfolio');

      final portfolioItem = {
        'url': res.url,
        'publicId': res.publicId,
      };

      await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
        'portfolio': FieldValue.arrayUnion([portfolioItem]),
        'portfolioPhotos': FieldValue.arrayUnion([res.url]),
        'workSamples': FieldValue.arrayUnion([res.url]),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        final strings = ref.read(appStringsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.isUrdu
                  ? 'تصویر کامیابی سے محفوظ ہو گئی!'
                  : 'Work photo uploaded successfully!',
            ),
            backgroundColor: AppColors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Cloudinary portfolio upload error: $e');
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
        ref.read(_step3UploadingProvider.notifier).setUploading(false);
      }
    }
  }

  Future<void> _deletePhoto(String id, List<Map<String, dynamic>> portfolio) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final item = portfolio.firstWhere(
      (e) => (e['publicId'] == id || e['url'] == id),
      orElse: () => <String, dynamic>{},
    );
    if (item.isNotEmpty) {
      await FirebaseFirestore.instance.collection('workers').doc(user.uid).update({
        'portfolio': FieldValue.arrayRemove([item]),
        if (item['url'] != null) 'portfolioPhotos': FieldValue.arrayRemove([item['url']]),
        if (item['url'] != null) 'workSamples': FieldValue.arrayRemove([item['url']]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _handleNext() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
          'onboarding': {'step': 'preview'},
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.workerStep4);
  }

  @override
  Widget build(BuildContext context) {
    final worker = ref.watch(currentWorkerProfileProvider).value;
    final rawPortfolio = worker?.portfolio ?? [];

    final samples = rawPortfolio.map((item) {
      final id = (item['publicId'] as String?) ?? (item['url'] as String?) ?? '';
      final url = item['url'] as String?;
      return WorkerWorkSampleModel(
        id: id,
        imageUrl: url,
        publicId: item['publicId'] as String?,
        icon: Icons.work_outline,
        backgroundColor: const Color(0xFF1E3A56),
        iconColor: Colors.white,
      );
    }).toList();

    final strings = ref.watch(appStringsProvider);
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerStep3Header(
              onBack: () => Navigator.maybePop(context),
            ),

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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            strings.showYourWork,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const WorkerStep3Dots(activeStep: 3),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Text(
                        strings.isUrdu
                            ? 'اپنے کیے گئے پچھلے کام کی تصاویر اپلوڈ کریں۔ اس سے گاہکوں کا آپ پر اعتماد بڑھتا ہے۔'
                            : 'Upload photos of your previous work. This helps customers trust your services.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 18),

                      if (ref.watch(_step3UploadingProvider))
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Column(
                              children: [
                                CircularProgressIndicator(color: AppColors.green),
                                SizedBox(height: 10),
                                Text(
                                  'Uploading to Cloudinary...',
                                  style: TextStyle(color: AppColors.navy, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        WorkerUploadBox(onTap: _pickPhoto),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${strings.uploadedPhotos} (${samples.length})',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          Text(
                            strings.myPortfolio,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      WorkerWorkSampleGrid(
                        samples: samples,
                        onDelete: (id) => _deletePhoto(id, rawPortfolio),
                      ),

                      const SizedBox(height: 14),

                      GestureDetector(
                        onTap: _pickPhoto,
                        child: Text(
                          strings.addMorePhotos,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.orange,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      const WorkerPortfolioInfo(),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.only(
                left: horizontalPadding,
                right: horizontalPadding,
                bottom: 16,
                top: 8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: WorkerStep3BottomButtons(
                    onBack: () => Navigator.maybePop(context),
                    onNext: _handleNext,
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
