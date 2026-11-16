import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/Providers/worker%20provider/home_nav/certifecate.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/onbording/worker_certifecate.dart';
import 'package:sahulatgher/view/worker%20portion/mianshell_worker.dart';

class WorkerCertificatesUploadScreen extends ConsumerWidget {
  const WorkerCertificatesUploadScreen({super.key});

  Future<void> _pickCertificate(
    BuildContext context,
    WidgetRef ref,
    int index,
    String certificateName,
  ) async {
    final file = await ImagePickerHelper.pickImageWithDialog(context);
    if (file != null) {
      ref.read(workerCertificateProvider.notifier).uploadCertificate(index, file.path);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$certificateName uploaded successfully!'),
            backgroundColor: AppColors.green,
          ),
        );
      }
    }
  }

  void _submitCertificates(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WorkerMainShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certificates = ref.watch(workerCertificateProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                children: [
                  WorkerCertificatesHeader(
                    onBack: () => Navigator.maybePop(context),
                    onMore: () {},
                  ),

                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(horizontalPadding),
                      children: [
                        const WorkerCertificateInfoCard(),

                        const SizedBox(height: 20),

                        for (int i = 0; i < certificates.length; i++) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Card(
                              color: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: certificates[i].isVerified
                                      ? AppColors.green
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: ListTile(
                                leading: Icon(
                                  certificates[i].icon,
                                  color: certificates[i].iconColor,
                                ),
                                title: Text(
                                  certificates[i].title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.navy,
                                  ),
                                ),
                                subtitle: Text(
                                  certificates[i].subtitle,
                                  style: TextStyle(
                                    color: certificates[i].isVerified
                                        ? AppColors.green
                                        : Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: TextButton.icon(
                                  onPressed: () => _pickCertificate(
                                    context,
                                    ref,
                                    i,
                                    certificates[i].title,
                                  ),
                                  icon: Icon(
                                    certificates[i].filePath != null
                                        ? Icons.refresh
                                        : (certificates[i].isVerified
                                            ? Icons.check
                                            : Icons.upload_file),
                                    color: certificates[i].isVerified
                                        ? AppColors.green
                                        : AppColors.orange,
                                    size: 18,
                                  ),
                                  label: Text(
                                    certificates[i].filePath != null
                                        ? 'Change'
                                        : (certificates[i].isVerified
                                            ? 'Verified'
                                            : 'Upload'),
                                    style: TextStyle(
                                      color: certificates[i].isVerified
                                          ? AppColors.green
                                          : AppColors.orange,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 10),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.only(
                      left: horizontalPadding,
                      right: horizontalPadding,
                      bottom: 16,
                      top: 8,
                    ),
                    child: WorkerCertificateSubmitButton(
                      onPressed: () => _submitCertificates(context),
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
