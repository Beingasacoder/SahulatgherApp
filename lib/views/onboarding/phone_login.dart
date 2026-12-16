import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';

class _PhoneLoginErrorNotifier extends AutoDisposeNotifier<String?> {
  @override
  String? build() => null;

  void setError(String? value) => state = value;
}

final _phoneLoginErrorProvider =
    NotifierProvider.autoDispose<_PhoneLoginErrorNotifier, String?>(
  _PhoneLoginErrorNotifier.new,
);

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Ensure previous auth state is reset so user is never auto-redirected to OTP on logout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authViewModelProvider.notifier).reset();
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String value, AppStrings strings) {
    final clean = value.trim();
    if (clean.isEmpty) {
      return strings.isUrdu
          ? 'براہ کرم اپنا فون نمبر درج کریں۔'
          : 'Please enter your phone number.';
    }

    if (clean.startsWith('0')) {
      if (!clean.startsWith('03')) {
        return strings.isUrdu
            ? 'موبائل نمبر 03 سے شروع ہونا چاہیے۔'
            : 'Mobile number must start with 03.';
      }
      if (clean.length != 11) {
        return strings.isUrdu
            ? 'فون نمبر 11 ہندسوں کا ہونا چاہیے۔ (مثال: 03001234567)'
            : 'Phone number must be 11 digits (e.g. 03001234567).';
      }
    } else {
      if (!clean.startsWith('3')) {
        return strings.isUrdu
            ? 'موبائل نمبر 3 سے شروع ہونا چاہیے۔ (مثال: 3001234567)'
            : 'Mobile number must start with 3 (e.g. 3001234567).';
      }
      if (clean.length != 10) {
        return strings.isUrdu
            ? 'فون نمبر 10 ہندسوں کا ہونا چاہیے۔ (مثال: 3001234567)'
            : 'Phone number must be 10 digits (e.g. 3001234567).';
      }
    }
    return null;
  }

  Future<void> _submitPhone() async {
    final strings = ref.read(appStringsProvider);
    final error = _validatePhone(_phoneController.text, strings);
    if (error != null) {
      ref.read(_phoneLoginErrorProvider.notifier).setError(error);
      return;
    }
    ref.read(_phoneLoginErrorProvider.notifier).setError(null);

    final raw = _phoneController.text.trim().replaceAll(RegExp(r'\s+'), '');
    String cleanDigits = raw.replaceAll(RegExp(r'\D'), '');
    if (cleanDigits.startsWith('92')) {
      cleanDigits = cleanDigits.substring(2);
    }
    if (cleanDigits.startsWith('0')) {
      cleanDigits = cleanDigits.substring(1);
    }
    final formattedPhone = '+92$cleanDigits';

    await ref.read(authViewModelProvider.notifier).sendOtp(formattedPhone);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final authState = ref.watch(authViewModelProvider);
    final isLoading = authState.status == AuthStatus.loading;
    final errorMessage = ref.watch(_phoneLoginErrorProvider);

    ref.listen<AuthState>(authViewModelProvider, (prev, next) {
      if (prev?.status != AuthStatus.codeSent &&
          next.status == AuthStatus.codeSent &&
          next.phoneNumber != null) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.otpVerification,
          arguments: next.phoneNumber,
        );
      } else if (next.status == AuthStatus.error) {
        final err = next.errorMessage ?? 'Error';
        String displayError = err;
        if (err.contains('operation is not allowed') ||
            err.contains('sign-in provider is disabled') ||
            err.contains('SMS unable to be sent')) {
          displayError = strings.isUrdu
              ? 'فائر بیس میں Phone Auth فعال نہیں ہے۔ Firebase Console > Authentication > Sign-in method میں Phone آن کریں اور Test Number درج کریں۔'
              : 'Phone sign-in is disabled in Firebase Console. Please enable "Phone" under Sign-in method and add your test number.';
        }
        ref.read(_phoneLoginErrorProvider.notifier).setError(displayError);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(displayError),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          strings.appName,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
                vertical: 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.welcomeToSahulat,
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 26),
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.enterPhoneSubtitle,
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 14),
                      height: 1.45,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Row(
                    children: [
                      Text('🇵🇰', style: TextStyle(fontSize: 20)),
                      SizedBox(width: 8),
                      Text(
                        '+92',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    onChanged: (value) {
                      if (ref.read(_phoneLoginErrorProvider) != null) {
                        ref
                            .read(_phoneLoginErrorProvider.notifier)
                            .setError(_validatePhone(value, strings));
                      }
                    },
                    onSubmitted: (_) => _submitPhone(),
                    style: const TextStyle(
                      fontSize: 16,
                      letterSpacing: 1,
                      color: AppColors.navy,
                    ),
                    decoration: InputDecoration(
                      hintText: '3XX XXXXXXX',
                      hintStyle: TextStyle(
                        color: AppColors.textGrey.withValues(alpha: 0.7),
                      ),
                      errorText: errorMessage,
                      errorMaxLines: 2,
                      errorStyle: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.green,
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.red.shade600,
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.red.shade700,
                          width: 1.8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _submitPhone,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.green.withValues(alpha: 0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              strings.sendOtp,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        strings.isUrdu
                            ? 'آپ کس طرح سہولت حاصل کرنا چاہتے ہیں؟ ہم اگلے مرحلے میں پوچھیں گے۔'
                            : 'How do you want to facilitate it? '
                                'We will ask in the next step.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 13),
                          height: 1.5,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: Responsive.hp(context, 3)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
