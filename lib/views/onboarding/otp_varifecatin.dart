import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/core/utils/role_navigation_helper.dart';
import 'package:sahulatgher/theme/app_color.dart';

class _OtpSecondsNotifier extends AutoDisposeNotifier<int> {
  static const int initialSeconds = 10 * 60;

  @override
  int build() => initialSeconds;

  void reset() => state = initialSeconds;
  void setZero() => state = 0;
  void decrement() => state = state > 0 ? state - 1 : 0;
}

final _otpSecondsProvider =
    NotifierProvider.autoDispose<_OtpSecondsNotifier, int>(
  _OtpSecondsNotifier.new,
);

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String phone;

  const OtpVerificationScreen({super.key, this.phone = '+92 300 1234567'});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startTimer();
    });
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    ref.read(_otpSecondsProvider.notifier).reset();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final current = ref.read(_otpSecondsProvider);
      if (current <= 1) {
        timer.cancel();
        ref.read(_otpSecondsProvider.notifier).setZero();
        final isUrdu = ref.read(appStringsProvider).isUrdu;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isUrdu
                  ? 'OTP کی مدت ختم ہو گئی ہے! برائے مہربانی دوبارہ کوشش کریں۔'
                  : 'OTP expired after 10 minutes. Please resend OTP or restart.',
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      } else {
        ref.read(_otpSecondsProvider.notifier).decrement();
      }
    });
  }

  String _formatTime(int secondsRemaining) {
    final m = (secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (secondsRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final otp = ref.watch(otpProvider);
    final strings = ref.watch(appStringsProvider);
    final authState = ref.watch(authViewModelProvider);
    final isLoading = authState.status == AuthStatus.loading;
    final secondsRemaining = ref.watch(_otpSecondsProvider);
    final isExpired = secondsRemaining <= 0;
    final formattedTime = _formatTime(secondsRemaining);

    final boxSize = Responsive.wp(context, 12).clamp(42.0, 56.0).toDouble();

    ref.listen(authViewModelProvider, (prev, next) {
      if (next.status == AuthStatus.error && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage ?? 'OTP verification failed'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          Text(
                            strings.otpTitle,
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context, 26),
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: Responsive.fontSize(context, 14),
                                height: 1.5,
                                color: AppColors.textGrey,
                              ),
                              children: [
                                TextSpan(text: '${strings.otpSubtitle} '),
                                TextSpan(
                                  text: widget.phone,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (index) {
                              return SizedBox(
                                width: boxSize,
                                height: boxSize,
                                child: TextField(
                                  key: ValueKey('otp_$index'),
                                  focusNode: _focusNodes[index],
                                  autofocus: index == 0,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  textInputAction: index == 5
                                      ? TextInputAction.done
                                      : TextInputAction.next,
                                  maxLength: 1,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: (value) {
                                    ref
                                        .read(otpProvider.notifier)
                                        .updateDigit(index, value);

                                    if (value.isNotEmpty && index < 5) {
                                      _focusNodes[index + 1].requestFocus();
                                    } else if (value.isEmpty && index > 0) {
                                      _focusNodes[index - 1].requestFocus();
                                    }
                                  },
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
                                  ),
                                  decoration: InputDecoration(
                                    counterText: '',
                                    contentPadding: EdgeInsets.zero,
                                    filled: true,
                                    fillColor: Colors.white,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: const BorderSide(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: const BorderSide(
                                        color: AppColors.orange,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 18,
                                    color: isExpired
                                        ? Colors.red.shade700
                                        : AppColors.textGrey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    formattedTime,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: isExpired
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isExpired
                                          ? Colors.red.shade700
                                          : AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: isLoading
                                    ? null
                                    : () {
                                        ref
                                            .read(authViewModelProvider.notifier)
                                            .sendOtp(widget.phone);
                                        _startTimer();
                                      },
                                child: Text(
                                  strings.isUrdu
                                      ? 'OTP دوبارہ بھیجیں'
                                      : 'Resend OTP',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSize(context, 14),
                                    fontWeight: FontWeight.w700,
                                    color: isLoading
                                        ? AppColors.textGrey
                                        : AppColors.navy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (isExpired) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    strings.isUrdu
                                        ? 'OTP موصول نہیں ہوا (10 منٹ مکمل)۔ برائے مہربانی دوبارہ بھیجیں یا لاگ ان دوبارہ شروع کریں۔'
                                        : 'OTP not received within 10 minutes. Please resend OTP or restart.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        AppRoutes.phoneLogin,
                                        (route) => false,
                                      );
                                    },
                                    icon: const Icon(Icons.refresh_rounded,
                                        size: 18),
                                    label: Text(
                                      strings.isUrdu
                                          ? 'دوبارہ شروع کریں'
                                          : 'Restart Phone Login',
                                    ),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.navy,
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: Responsive.buttonHeight(context),
                      child: ElevatedButton(
                        onPressed: (otp.every((digit) => digit.isNotEmpty) &&
                                !isLoading &&
                                !isExpired)
                            ? () async {
                                final smsCode = otp.join();
                                final notifier =
                                    ref.read(authViewModelProvider.notifier);
                                final credential =
                                    await notifier.verifyOtp(smsCode);
                                if (credential != null && context.mounted) {
                                  await RoleNavigationHelper
                                      .navigateToExistingRoleOrSelection(
                                    context,
                                    ref,
                                  );
                                }
                              }
                            : null,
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
                                strings.verifyAndProceed,
                                style: const TextStyle(
                                  fontSize: 16,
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
      ),
    );
  }
}
