import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/business_service.dart';
import 'package:sahulatgher/core/services/stats_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/business/rejister.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/business/business_provider.dart';
import 'package:sahulatgher/views/widgets/business_widgets/rejister.dart';

class _BusinessRegUiState {
  final bool isLoading;
  final bool submittedOnce;

  const _BusinessRegUiState({
    this.isLoading = false,
    this.submittedOnce = false,
  });

  _BusinessRegUiState copyWith({bool? isLoading, bool? submittedOnce}) {
    return _BusinessRegUiState(
      isLoading: isLoading ?? this.isLoading,
      submittedOnce: submittedOnce ?? this.submittedOnce,
    );
  }
}

class _BusinessRegUiNotifier extends AutoDisposeNotifier<_BusinessRegUiState> {
  @override
  _BusinessRegUiState build() => const _BusinessRegUiState();

  void setLoading(bool value) => state = state.copyWith(isLoading: value);
  void markSubmitted() => state = state.copyWith(submittedOnce: true);
}

final _businessRegUiProvider =
    NotifierProvider.autoDispose<_BusinessRegUiNotifier, _BusinessRegUiState>(
  _BusinessRegUiNotifier.new,
);

class BusinessRegistrationScreen extends ConsumerStatefulWidget {
  const BusinessRegistrationScreen({super.key});

  @override
  ConsumerState<BusinessRegistrationScreen> createState() =>
      _BusinessRegistrationScreenState();
}

class _BusinessRegistrationScreenState
    extends ConsumerState<BusinessRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameCtrl = TextEditingController();
  final _contactPersonCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _ntnCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _customBusinessTypeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = ref.read(businessRegistrationProvider);
    _companyNameCtrl.text = initial.companyName;
    _contactPersonCtrl.text = initial.contactPerson;
    _phoneCtrl.text = initial.phoneNumber;
    _ntnCtrl.text = initial.ntnNumber;
    _cityCtrl.text = initial.city;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final notifier = ref.read(businessRegistrationProvider.notifier);
        if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
          final digits = user.phoneNumber!.replaceAll(RegExp(r'\D'), '');
          final local = digits.startsWith('92') ? digits.substring(2) : digits;
          notifier.updatePhoneNumber(local);
          if (_phoneCtrl.text.isEmpty) _phoneCtrl.text = local;
        }

        try {
          final bizService = ref.read(businessServiceProvider);
          final existing = await bizService.getBusiness(user.uid);
          if (existing != null && mounted) {
            final cName = (existing['companyName'] as String?) ?? '';
            final cPerson = (existing['contactPerson'] as String?) ?? '';
            final bType = (existing['businessType'] as String?) ?? '';
            final city = (existing['city'] as String?) ?? '';
            if (cName.isNotEmpty) {
              notifier.updateCompanyName(cName);
              if (_companyNameCtrl.text.isEmpty) _companyNameCtrl.text = cName;
            }
            if (cPerson.isNotEmpty) {
              notifier.updateContactPerson(cPerson);
              if (_contactPersonCtrl.text.isEmpty) {
                _contactPersonCtrl.text = cPerson;
              }
            }
            if (bType.isNotEmpty) {
              if (BusinessRegistrationModel.allowedBusinessTypes
                  .contains(bType)) {
                notifier.updateBusinessType(bType);
              } else {
                notifier.updateBusinessType('Other');
                if (_customBusinessTypeCtrl.text.isEmpty) {
                  _customBusinessTypeCtrl.text = bType;
                }
              }
            }
            if (city.isNotEmpty) {
              notifier.updateCity(city);
              if (_cityCtrl.text.isEmpty) _cityCtrl.text = city;
            }
          }
          final ntn = await bizService.getNtnNumber(user.uid);
          if (ntn != null && ntn.isNotEmpty && mounted) {
            notifier.updateNtnNumber(ntn);
            if (_ntnCtrl.text.isEmpty) _ntnCtrl.text = ntn;
          }
        } catch (_) {}
      }
    });
  }

  @override
  void dispose() {
    _companyNameCtrl.dispose();
    _contactPersonCtrl.dispose();
    _phoneCtrl.dispose();
    _ntnCtrl.dispose();
    _cityCtrl.dispose();
    _customBusinessTypeCtrl.dispose();
    super.dispose();
  }

  String _formatPhoneE164(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('92') && digits.length >= 12) return '+$digits';
    if (digits.startsWith('0') && digits.length == 11) {
      return '+92${digits.substring(1)}';
    }
    return '+92$digits';
  }

  Future<void> _registerBusiness() async {
    ref.read(_businessRegUiProvider.notifier).markSubmitted();
    final isValid = _formKey.currentState?.validate() ?? false;
    final strings = ref.read(appStringsProvider);
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.pleaseCompleteRequiredFields),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final business = ref.read(businessRegistrationProvider);
    final companyName = _companyNameCtrl.text.trim();
    final contactPerson = _contactPersonCtrl.text.trim();
    final ntn = _ntnCtrl.text.trim();
    final cityArea = _cityCtrl.text.trim();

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

    ref.read(_businessRegUiProvider.notifier).setLoading(true);

    try {
      final rawPhone = business.phoneNumber.trim().isNotEmpty
          ? business.phoneNumber.trim()
          : (user.phoneNumber ?? '');
      final formattedPhone = _formatPhoneE164(rawPhone);

      final parts = cityArea.split(',').map((e) => e.trim()).toList();
      final city = parts.first.isNotEmpty ? parts.first : 'Lahore';
      final area = parts.length > 1 ? parts.sublist(1).join(', ') : '';

      final resolvedBusinessType = business.businessType == 'Other'
          ? _customBusinessTypeCtrl.text.trim()
          : business.businessType.trim();

      await ref.read(businessServiceProvider).registerBusiness(
            uid: user.uid,
            companyName: companyName,
            contactPerson: contactPerson,
            phone: formattedPhone.isNotEmpty
                ? formattedPhone
                : (user.phoneNumber ?? ''),
            businessType: resolvedBusinessType.isNotEmpty
                ? resolvedBusinessType
                : 'Construction',
            ntnNumber: ntn,
            city: city,
            area: area,
            statsService: ref.read(statsServiceProvider),
          );

      await ref.read(firestoreServiceProvider).saveUser(
            uid: user.uid,
            phone: formattedPhone.isNotEmpty
                ? formattedPhone
                : (user.phoneNumber ?? ''),
            role: 'business',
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
        ref.read(_businessRegUiProvider.notifier).setLoading(false);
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
                  child: Form(
                    key: _formKey,
                    autovalidateMode:
                        ref.watch(_businessRegUiProvider).submittedOnce
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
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
                          controller: _companyNameCtrl,
                          onChanged: notifier.updateCompanyName,
                          validator: (v) {
                            final val = (v ?? '').trim();
                            if (val.isEmpty) {
                              return strings.isUrdu
                                  ? 'کمپنی کا نام درج کریں'
                                  : 'Company name is required';
                            }
                            if (val.length < 3) {
                              return strings.isUrdu
                                  ? 'کم از کم 3 حروف'
                                  : 'Enter at least 3 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        BusinessFormField(
                          label: strings.contactPerson,
                          hint: strings.contactPersonHint,
                          controller: _contactPersonCtrl,
                          onChanged: notifier.updateContactPerson,
                          validator: (v) {
                            if ((v ?? '').trim().isEmpty) {
                              return strings.isUrdu
                                  ? 'رابطہ شخص کا نام درج کریں'
                                  : 'Contact person is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        BusinessPhoneField(
                          initialValue: business.phoneNumber,
                          controller: _phoneCtrl,
                          onChanged: notifier.updatePhoneNumber,
                          validator: (v) {
                            final digits =
                                (v ?? '').replaceAll(RegExp(r'\D'), '');
                            if (digits.length < 10) {
                              return strings.isUrdu
                                  ? 'درست 10 ہندسوں کا نمبر درج کریں'
                                  : 'Enter a 10-digit phone number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        BusinessTypeDropdown(
                          label: strings.businessType,
                          value: business.businessType,
                          items: BusinessRegistrationModel.allowedBusinessTypes,
                          onChanged: notifier.updateBusinessType,
                        ),
                        if (business.businessType == 'Other') ...[
                          const SizedBox(height: 16),
                          BusinessFormField(
                            label: strings.isUrdu
                                ? 'اپنا کاروبار درج کریں'
                                : 'Specify Your Business',
                            hint: strings.isUrdu
                                ? 'جیسے کہ لاجسٹکس، ٹیکسٹائل، سیکیورٹی...'
                                : 'e.g. Logistics, Textile, Security...',
                            controller: _customBusinessTypeCtrl,
                            onChanged: (_) {},
                            validator: (v) {
                              if (business.businessType == 'Other' &&
                                  (v ?? '').trim().isEmpty) {
                                return strings.isUrdu
                                    ? 'براہ کرم اپنے کاروبار کی قسم درج کریں'
                                    : 'Please enter your business type';
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: BusinessFormField(
                                label: strings.ntnNumber,
                                hint: strings.ntnHint,
                                controller: _ntnCtrl,
                                keyboardType: TextInputType.number,
                                maxLength: 9,
                                onChanged: notifier.updateNtnNumber,
                                validator: (v) {
                                  final val = (v ?? '').trim();
                                  if (val.isNotEmpty &&
                                      !RegExp(r'^[0-9]{9}$').hasMatch(val)) {
                                    return strings.isUrdu
                                        ? '9 ہندسے درج کریں'
                                        : 'Enter 9 digits';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: BusinessFormField(
                                label: strings.cityArea,
                                hint: strings.cityHint,
                                controller: _cityCtrl,
                                onChanged: notifier.updateCity,
                                validator: (v) {
                                  if ((v ?? '').trim().isEmpty) {
                                    return strings.isUrdu
                                        ? 'شہر درج کریں'
                                        : 'City is required';
                                  }
                                  return null;
                                },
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
                    isLoading: ref.watch(_businessRegUiProvider).isLoading,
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
