import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/worker%20provider/home_nav/varifecation.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/onbording/worker%20varifecation/worker_varifecation.dart';

class WorkerVerificationStatusScreen extends ConsumerWidget {
  const WorkerVerificationStatusScreen({super.key});

  void _openDashboard(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.workerMainShell,
      (route) => false,
    );
  }

  void _openCertificateUpload(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.workerCertificates,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(workerVerificationProvider);
    final strings = ref.watch(appStringsProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);
    final buttonHeight = Responsive.buttonHeight(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerVerificationHeader(
              onBack: () => Navigator.maybePop(context),
              onMore: () {},
            ),

            Expanded(
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: 16,
                      ),
                      children: [
                        const WorkerVerificationBanner(
                          completedDocuments: 3,
                          totalDocuments: 5,
                        ),

                        const SizedBox(height: 20),

                        Text(
                          strings.isUrdu ? 'آپ کی دستاویزات' : 'Your Documents',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF16365C),
                          ),
                        ),

                        const SizedBox(height: 12),

                        ...documents.map((document) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: WorkerVerificationDocumentCard(
                              document: document,
                              onUpload: document.id == '5'
                                  ? () => _openCertificateUpload(context)
                                  : null,
                            ),
                          );
                        }),

                        const SizedBox(height: 8),

                        const WorkerVerificationInfo(),

                        const SizedBox(height: 16),

                        SizedBox(
                          height: buttonHeight,
                          child: WorkerDashboardButton(
                            onPressed: () => _openDashboard(context),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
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
