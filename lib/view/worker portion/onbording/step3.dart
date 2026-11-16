import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/certifecate.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/onbording/step3.dart';

class WorkerOnboardingStep3Screen extends ConsumerWidget {
  const WorkerOnboardingStep3Screen({super.key});

  Future<void> _pickPhoto(BuildContext context, WidgetRef ref) async {
    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file != null) {
      ref.read(workerWorkSampleProvider.notifier).addSample(file.path);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

                      WorkerUploadBox(
                        onTap: () => _pickPhoto(context, ref),
                      ),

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
                        onTap: () => _pickPhoto(context, ref),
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