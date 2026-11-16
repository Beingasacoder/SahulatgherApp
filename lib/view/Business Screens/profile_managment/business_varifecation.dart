import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/business%20provider/business%20provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/model/business%20modal/business_narifecation.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/view/widgets/business_widgets/business_varifecation.dart';

class BusinessVerificationScreen extends ConsumerWidget {
  const BusinessVerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                      const SizedBox(height: 38),

                      const VerificationInfoBanner(),

                      const SizedBox(height: 10),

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

                        return VerificationDocumentCard(
                          title: docTitle,
                          description: docDesc,
                          isUploaded: isUploaded,
                          onUpload: () {
                            ref
                                .read(businessVerificationProvider.notifier)
                                .update((state) {
                                  return {...state, document.id: 'Selected'};
                                });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  strings.isUrdu
                                      ? '$docTitle منتخب ہو گئی'
                                      : '$docTitle selected',
                                ),
                              ),
                            );
                          },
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
                      onPressed: () {
                        if (uploadedDocuments.length !=
                            BusinessVerificationData.documents.length) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                strings.selectAllDocumentsWarning,
                              ),
                            ),
                          );
                          return;
                        }

                        ref
                                .read(
                                  businessVerificationSubmittedProvider
                                      .notifier,
                                )
                                .state =
                            true;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(strings.documentsSubmittedForReview),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: Text(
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
