import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/business_widgets/rejister.dart';

class BusinessRegistrationScreen extends ConsumerWidget {
  const BusinessRegistrationScreen({super.key});

  void _registerBusiness(BuildContext context, WidgetRef ref) {
    final business = ref.read(businessRegistrationProvider);
    final strings = ref.read(appStringsProvider);

    if (business.companyName.trim().isEmpty ||
        business.contactPerson.trim().isEmpty ||
        business.phoneNumber.trim().isEmpty ||
        business.businessType.trim().isEmpty ||
        business.city.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.pleaseCompleteRequiredFields)),
      );
      return;
    }

    if (business.phoneNumber.trim().length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.validPhoneRequired),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.businessRegisteredSuccess),
        backgroundColor: AppColors.green,
      ),
    );

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.businessMainShell,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);
    final buttonHeight = Responsive.buttonHeight(context);

    final business = ref.watch(businessRegistrationProvider);
    final notifier = ref.read(businessRegistrationProvider.notifier);
    final strings = ref.watch(appStringsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        body: Column(
          children: [
            BusinessRegistrationHeader(
              onBack: () => Navigator.maybePop(context),
            ),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      14,
                      horizontalPadding,
                      12,
                    ),
                    children: [
                      BusinessFormField(
                        label: strings.companyName,
                        hint: strings.companyNameHint,
                        initialValue: business.companyName,
                        onChanged: notifier.updateCompanyName,
                      ),

                      const SizedBox(height: 16),

                      BusinessFormField(
                        label: strings.contactPerson,
                        hint: strings.contactPersonHint,
                        initialValue: business.contactPerson,
                        onChanged: notifier.updateContactPerson,
                      ),

                      const SizedBox(height: 16),

                      BusinessPhoneField(
                        initialValue: business.phoneNumber,
                        onChanged: notifier.updatePhoneNumber,
                      ),

                      const SizedBox(height: 18),

                      BusinessFormField(
                        label: strings.businessType,
                        hint: strings.businessTypeHint,
                        initialValue: business.businessType,
                        onChanged: notifier.updateBusinessType,
                      ),

                      const SizedBox(height: 16),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: BusinessFormField(
                              label: strings.ntnNumber,
                              hint: strings.ntnHint,
                              initialValue: business.ntnNumber,
                              keyboardType: TextInputType.number,
                              maxLength: 9,
                              onChanged: notifier.updateNtnNumber,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: BusinessFormField(
                              label: strings.cityArea,
                              hint: strings.cityHint,
                              initialValue: business.city,
                              onChanged: notifier.updateCity,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      const BusinessVerificationNotice(),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                8,
                horizontalPadding,
                16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: BusinessRegisterButton(
                    height: buttonHeight,
                    onPressed: () => _registerBusiness(context, ref),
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
