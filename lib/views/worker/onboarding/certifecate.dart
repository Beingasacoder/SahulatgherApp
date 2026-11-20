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
import 'package:sahulatgher/views/widgets/worker_widgets/certifecate.dart';

class WorkerCertificatesUploadScreen extends ConsumerWidget {
  const WorkerCertificatesUploadScreen({super.key});

  Future<void> _pickCertificate(
    BuildContext context,
    WidgetRef ref,
    int index,
    String title,
  ) async {
    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file != null) {
      ref.read(workerCertificateProvider.notifier).uploadCertificate(index, file.path);
      
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          final storageService = ref.read(storageServiceProvider);
          String cloudinaryUrl;
          if (index == 0) {
            cloudinaryUrl = await storageService.uploadCnic(user.uid, File(file.path));
            await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
              'cnicUrl': cloudinaryUrl,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
          } else {
            cloudinaryUrl = await storageService.uploadCertificate(user.uid, File(file.path));
            await FirebaseFirestore.instance.collection('workers').doc(user.uid).set({
              'certificateUrl': cloudinaryUrl,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
          }
        } catch (e) {
          debugPrint('Cloudinary certificate upload error: $e');
        }
      }

      if (context.mounted) {
        final strings = ref.read(appStringsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.isUrdu
                  ? '$title کامیابی سے کلاؤڈ نری پر محفوظ ہو گیا!'
                  : '$title saved to Cloudinary successfully!',
            ),
            backgroundColor: AppColors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certificates = ref.watch(workerCertificateProvider);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.contentMaxWidth(context),
              ),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.navy,
                            size: 22,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),

                        Expanded(
                          child: Text(
                            isUrdu ? 'سرٹیفکیٹ اپ لوڈ' : strings.step4Title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),

                        IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.more_horiz,
                            color: AppColors.navy,
                            size: 24,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(
                        Responsive.horizontalPadding(context),
                      ),
                      children: [
                        const CertificateIntroCard(),

                        const SizedBox(height: 20),

                        // Certificate Cards
                        for (int i = 0; i < certificates.length; i++) ...[
                          CertificateInfoCard(
                            icon: certificates[i].icon,
                            iconColor: certificates[i].iconColor,
                            title: certificates[i].localizedTitle(isUrdu),
                            subtitle: certificates[i].localizedSubtitle(isUrdu),
                            subtitleColor: certificates[i].isVerified
                                ? AppColors.green
                                : const Color(0xFF9CA3AF),
                            hasBorderHighlight: certificates[i].isVerified,
                            filePath: certificates[i].filePath,
                            trailing: certificates[i].filePath != null
                                ? CertificateUploadButton(
                                    label: isUrdu ? 'تبدیل کریں' : 'Change',
                                    isUploaded: true,
                                    onTap: () => _pickCertificate(
                                      context,
                                      ref,
                                      i,
                                      certificates[i].localizedTitle(isUrdu),
                                    ),
                                  )
                                : (certificates[i].isVerified
                                    ? const CertificateVerifiedIcon()
                                    : CertificateUploadButton(
                                        label: isUrdu ? 'اپ لوڈ کریں' : 'Upload',
                                        isUploaded: false,
                                        onTap: () => _pickCertificate(
                                          context,
                                          ref,
                                          i,
                                          certificates[i].localizedTitle(isUrdu),
                                        ),
                                      )),
                          ),

                          if (i != certificates.length - 1)
                            const SizedBox(height: 14),
                        ],

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  // Submit Button
                  Padding(
                    padding: EdgeInsets.only(
                      left: Responsive.horizontalPadding(context),
                      right: Responsive.horizontalPadding(context),
                      bottom: 16,
                      top: 8,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: Responsive.buttonHeight(context),
                      child: ElevatedButton(
                        onPressed: () async {
                          final user = FirebaseAuth.instance.currentUser;
                          if (user != null) {
                            try {
                              await FirebaseFirestore.instance
                                  .collection('workers')
                                  .doc(user.uid)
                                  .set({
                                'verificationStatus': 'pending',
                                'updatedAt': FieldValue.serverTimestamp(),
                              }, SetOptions(merge: true));
                            } catch (_) {}
                          }
                          if (!context.mounted) return;
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.workerVerification,
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          isUrdu ? 'محفوظ کریں اور جمع کروائیں' : strings.submit,
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 15),
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }
}
