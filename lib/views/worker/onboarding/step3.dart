import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/certifecate.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/storage_service.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/onboarding/step3.dart';

class WorkerOnboardingStep3Screen extends ConsumerStatefulWidget {
  const WorkerOnboardingStep3Screen({super.key});

  @override
  ConsumerState<WorkerOnboardingStep3Screen> createState() =>
      _WorkerOnboardingStep3ScreenState();
}

class _WorkerOnboardingStep3ScreenState
    extends ConsumerState<WorkerOnboardingStep3Screen> {
  bool _isUploading = false;

  Future<void> _pickPhoto() async {
    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file == null) return;

    ref.read(workerWorkSampleProvider.notifier).addSample(file.path);

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() => _isUploading = true);
      try {
        final storageService = ref.read(storageServiceProvider);
        final cloudinaryUrl = await storageService.uploadPortfolioImage(
          workerId: user.uid,
          file: File(file.path),
        );

        await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
          'portfolioPhotos': FieldValue.arrayUnion([cloudinaryUrl]),
          'workSamples': FieldValue.arrayUnion([cloudinaryUrl]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        if (mounted) {
          final strings = ref.read(appStringsProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                strings.isUrdu
                    ? 'تصویر کلاؤڈ نری پر کامیابی سے محفوظ ہو گئی!'
                    : 'Work photo saved to Cloudinary successfully!',
              ),
              backgroundColor: AppColors.green,
            ),
          );
        }
      } catch (e) {
        debugPrint('Cloudinary portfolio upload error: $e');
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final samples = ref.watch(workerWorkSampleProvider);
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

                      if (_isUploading)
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
                        onDelete: (id) {
                          ref
                              .read(workerWorkSampleProvider.notifier)
                              .removeSample(id);
                        },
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
                    onNext: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.workerStep4,
                      );
                    },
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
