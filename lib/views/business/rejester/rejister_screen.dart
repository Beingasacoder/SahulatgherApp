import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/business_widgets/rejister.dart';

class BusinessRegistrationScreen extends ConsumerStatefulWidget {
  const BusinessRegistrationScreen({super.key});

  @override
  ConsumerState<BusinessRegistrationScreen> createState() =>
      _BusinessRegistrationScreenState();
}

class _BusinessRegistrationScreenState
    extends ConsumerState<BusinessRegistrationScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final notifier = ref.read(businessRegistrationProvider.notifier);
        // Pre-fill phone if available from auth
        if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
          final digits =
              user.phoneNumber!.replaceAll(RegExp(r'\D'), '');
          final local = digits.startsWith('92') ? digits.substring(2) : digits;
          notifier.updatePhoneNumber(local);
        }

        // Check if existing business data exists in Firestore
        try {
          final existing =
              await ref.read(businessServiceProvider).getBusiness(user.uid);
          if (existing != null && mounted) {
            if ((existing['companyName'] as String?)?.isNotEmpty == true) {
              notifier.updateCompanyName(existing['companyName']);
            }
            if ((existing['contactPerson'] as String?)?.isNotEmpty == true) {
              notifier.updateContactPerson(existing['contactPerson']);
            }
            if ((existing['businessType'] as String?)?.isNotEmpty == true) {
              notifier.updateBusinessType(existing['businessType']);
            }
            if ((existing['city'] as String?)?.isNotEmpty == true) {
              notifier.updateCity(existing['city']);
            }
            if ((existing['ntnNumber'] as String?)?.isNotEmpty == true) {
              notifier.updateNtnNumber(existing['ntnNumber']);
            }
          }
        } catch (_) {}
      }
    });
  }

  Future<void> _registerBusiness() async {
    final business = ref.read(businessRegistrationProvider);
    final strings = ref.read(appStringsProvider);

    if (business.companyName.trim().isEmpty ||
        business.contactPerson.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.pleaseCompleteRequiredFields),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final user = ref.read(authServiceProvider).currentUser ??
        FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.isUrdu
              ? 'صارف لاگ ان نہیں ہے۔ براہ کرم لاگ ان کریں۔'
              : 'User not logged in. Please sign in.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final phone = business.phoneNumber.trim().isNotEmpty
          ? business.phoneNumber.trim()
          : (user.phoneNumber ?? '');

      // 1. Save to businesses/{uid} in Firestore
      await ref.read(businessServiceProvider).saveBusinessProfile(
            uid: user.uid,
            companyName: business.companyName.trim(),
            contactPerson: business.contactPerson.trim(),
            phone: phone,
            businessType: business.businessType.trim().isNotEmpty
                ? business.businessType.trim()
                : 'Construction & Real Estate',
            ntnNumber: business.ntnNumber.trim(),
            city: business.city.trim().isNotEmpty
                ? business.city.trim()
                : 'Lahore',
          );

      // 2. Save user role to users/{uid}
      await ref.read(firestoreServiceProvider).saveUser(
            uid: user.uid,
            phone: phone,
            role: 'business',
          );
      await ref.read(firestoreServiceProvider).updateUserProfile(
            uid: user.uid,
            name: business.companyName.trim(),
            phone: phone,
            city: business.city.trim().isNotEmpty
                ? business.city.trim()
                : 'Lahore',
          );

      if (!mounted) return;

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
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.isUrdu
              ? 'خرابی پیش آئی: $e'
              : 'Error registering business: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    isLoading: _isLoading,
                    onPressed: _registerBusiness,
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
