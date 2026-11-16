import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/Providers/worker%20provider/home_nav/worker%20bottom%20nav%20provider/worker_bids.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/bid%20widgets/worker_job_compleat.dart';
import 'package:sahulatgher/view/worker%20portion/dashbord/worker%20profile/worker_rating_client.dart';

class WorkerKaamMukammalScreen extends ConsumerStatefulWidget {
  const WorkerKaamMukammalScreen({super.key});

  @override
  ConsumerState<WorkerKaamMukammalScreen> createState() =>
      _WorkerKaamMukammalScreenState();
}

class _WorkerKaamMukammalScreenState
    extends ConsumerState<WorkerKaamMukammalScreen> {
  String? _beforePhoto;
  String? _afterPhoto;

  Future<void> _pickPhoto(bool isBefore, AppStrings strings) async {
    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file != null) {
      setState(() {
        if (isBefore) {
          _beforePhoto = file.path;
        } else {
          _afterPhoto = file.path;
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isBefore
                  ? (strings.isUrdu
                      ? 'کام سے پہلے کی تصویر کامیابی سے منسلک ہو گئی!'
                      : 'Before Photo attached successfully!')
                  : (strings.isUrdu
                      ? 'کام کے بعد کی تصویر کامیابی سے منسلک ہو گئی!'
                      : 'After Photo attached successfully!'),
            ),
            backgroundColor: AppColors.green,
          ),
        );
      }
    }
  }

  void _completeJob(AppStrings strings) {
    if (_afterPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.isUrdu
                ? 'براہ کرم مکمل کام کے ثبوت کے طور پر بعد کی تصویر اپلوڈ کریں۔'
                : 'Please upload an After Photo as proof of completed work.',
          ),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WorkerRateClientScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);
    final payment = ref.watch(workerJobCompletedProvider);
    final strings = ref.watch(appStringsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerJobCompletedHeader(onBack: () => Navigator.maybePop(context)),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.all(horizontalPadding),
                    children: [
                      Text(
                        strings.isUrdu
                            ? 'کام مکمل کرنے کے بعد تصاویر اور تفصیلات جمع کروائیں تاکہ ادائیگی جاری کی جا سکے۔'
                            : 'After completing the job, submit photos and details so the payment can be released.',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 20),

                      WorkerCompletedSectionTitle(
                        title: strings.isUrdu
                            ? 'کام کے تصویری ثبوت'
                            : 'Proof of Work Photos',
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: WorkerProofPhotoBox(
                              title: strings.isUrdu ? 'پہلے کی تصویر' : 'Before Photo',
                              subtitle: strings.isUrdu ? '(اختیاری)' : '(Optional)',
                              imagePath: _beforePhoto,
                              onTap: () => _pickPhoto(true, strings),
                              onRemove: _beforePhoto != null
                                  ? () {
                                      setState(() {
                                        _beforePhoto = null;
                                      });
                                    }
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: WorkerProofPhotoBox(
                              title: strings.isUrdu ? 'بعد کی تصویر' : 'After Photo',
                              subtitle: strings.isUrdu ? '(لازمی)' : '(Required)',
                              imagePath: _afterPhoto,
                              onTap: () => _pickPhoto(false, strings),
                              onRemove: _afterPhoto != null
                                  ? () {
                                      setState(() {
                                        _afterPhoto = null;
                                      });
                                    }
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      WorkerCompletedSectionTitle(
                        title: strings.isUrdu
                            ? 'ادائیگی کی تفصیل'
                            : 'Payment Breakdown',
                      ),

                      const SizedBox(height: 10),

                      WorkerPaymentSummary(payment: payment),

                      const SizedBox(height: 20),

                      const WorkerCompletionNotice(),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(horizontalPadding),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: WorkerCompleteJobButton(
                    onPressed: () => _completeJob(strings),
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
