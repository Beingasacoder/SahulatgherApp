import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/models/firebase/platform_settings_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/views/widgets/confirm_booking_widget.dart';

class _ConfirmBookingUiState {
  final DateTime scheduledAt;
  final String paymentKey;
  final bool isSubmitting;

  const _ConfirmBookingUiState({
    required this.scheduledAt,
    this.paymentKey = 'cash',
    this.isSubmitting = false,
  });

  _ConfirmBookingUiState copyWith({
    DateTime? scheduledAt,
    String? paymentKey,
    bool? isSubmitting,
  }) {
    return _ConfirmBookingUiState(
      scheduledAt: scheduledAt ?? this.scheduledAt,
      paymentKey: paymentKey ?? this.paymentKey,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class _ConfirmBookingNotifier extends AutoDisposeNotifier<_ConfirmBookingUiState> {
  @override
  _ConfirmBookingUiState build() => _ConfirmBookingUiState(
        scheduledAt: DateTime.now().add(const Duration(hours: 2)),
      );

  void setScheduledAt(DateTime dt) => state = state.copyWith(scheduledAt: dt);
  void setPaymentKey(String key) => state = state.copyWith(paymentKey: key);
  void setSubmitting(bool value) => state = state.copyWith(isSubmitting: value);
}

final _confirmBookingUiProvider = NotifierProvider.autoDispose<
    _ConfirmBookingNotifier, _ConfirmBookingUiState>(
  _ConfirmBookingNotifier.new,
);

class ConfirmBookingScreen extends ConsumerStatefulWidget {
  final ConfirmBookingModel? customBooking;

  const ConfirmBookingScreen({super.key, this.customBooking});

  @override
  ConsumerState<ConfirmBookingScreen> createState() =>
      _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends ConsumerState<ConfirmBookingScreen> {

  String _formatDateLabel(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]} · $h:$m $p';
  }

  String _formatTimeLabel(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }

  Future<void> _pickDateTime(bool isUrdu) async {
    final now = DateTime.now();
    final currentScheduled = ref.read(_confirmBookingUiProvider).scheduledAt;
    final date = await showDatePicker(
      context: context,
      initialDate: currentScheduled.isAfter(now) ? currentScheduled : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentScheduled),
    );
    if (time == null || !mounted) return;
    final candidate =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (candidate.isBefore(now.add(const Duration(hours: 1)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'کم از کم 1 گھنٹے بعد کا وقت منتخب کریں'
                : 'Please select a time at least 1 hour ahead',
          ),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }
    ref.read(_confirmBookingUiProvider.notifier).setScheduledAt(candidate);
  }

  Future<void> _pickPaymentMethod(
    bool isUrdu,
    PlatformSettingsModel settings,
  ) async {
    final options = <(String key, String label)>[
      if (settings.codEnabled)
        (
          'cash',
          isUrdu ? 'کام مکمل ہونے پر نقد (Cash)' : 'Cash on completion'
        ),
      if (settings.jazzcashEnabled) ('jazzcash', 'JazzCash'),
      if (settings.easypaisaEnabled) ('easypaisa', 'EasyPaisa'),
    ];
    if (options.isEmpty) return;

    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(
              isUrdu ? 'ادائیگی کا طریقہ منتخب کریں' : 'Select Payment Method',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            ...options.map((opt) => ListTile(
                  leading: const Icon(
                    Icons.payments_outlined,
                    color: AppColors.green,
                  ),
                  title: Text(
                    opt.$2,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => Navigator.pop(ctx, opt.$1),
                )),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
    if (picked != null) {
      ref.read(_confirmBookingUiProvider.notifier).setPaymentKey(picked);
    }
  }

  String _paymentLabel(String key, bool isUrdu) {
    switch (key) {
      case 'jazzcash':
        return 'JazzCash';
      case 'easypaisa':
        return 'EasyPaisa';
      default:
        return isUrdu ? 'کام مکمل ہونے پر نقد (Cash)' : 'Cash on completion';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final userProfile = ref.watch(currentUserProfileProvider).value;
    final defaultAddr = ref.watch(defaultAddressProvider);
    final settings =
        ref.watch(platformSettingsProvider).value ?? const PlatformSettingsModel();

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final baseBooking = widget.customBooking ??
        (routeArgs is ConfirmBookingModel ? routeArgs : null) ??
        const ConfirmBookingModel(
          workerName: '',
          workerInitials: '',
          service: '',
          dateTime: '',
          address: '',
          paymentMethod: 'Cash on completion',
          serviceCharge: 0,
          platformFee: 50,
        );

    final effectiveAddress = defaultAddr?.fullAddress.isNotEmpty == true
        ? defaultAddr!.fullAddress
        : (userProfile?.city?.isNotEmpty == true
            ? userProfile!.city!
            : baseBooking.address);

    final uiState = ref.watch(_confirmBookingUiProvider);
    final platformFee = baseBooking.serviceCharge > 0
        ? ((baseBooking.serviceCharge * 5) / 100).round()
        : 0;

    final displayBooking = baseBooking.copyWith(
      dateTime: _formatDateLabel(uiState.scheduledAt),
      address: effectiveAddress,
      paymentMethod: _paymentLabel(uiState.paymentKey, isUrdu),
      serviceCharge: baseBooking.serviceCharge,
      platformFee: platformFee,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          isUrdu ? 'بکنگ کی تصدیق' : 'Confirm Booking',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((userProfile?.dueAmount ?? 0) > 0) ...[
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFDE68A)),
                            ),
                            child: Text(
                              isUrdu
                                  ? 'آپ کے ذمے Rs ${userProfile!.dueAmount} بقایا کینسلیشن فیس ہے۔'
                                  : 'Pending cancellation fee due: Rs ${userProfile!.dueAmount}',
                              style: const TextStyle(
                                color: Color(0xFF92400E),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        ConfirmWorkerCard(booking: displayBooking),
                        const SizedBox(height: 16),
                        ConfirmBookingDetails(
                          booking: displayBooking,
                          onDateTimeTap: () => _pickDateTime(isUrdu),
                          onAddressTap: () {
                            Navigator.of(context, rootNavigator: true).pushNamed(
                              AppRoutes.clientSavedAddresses,
                            );
                          },
                          onPaymentMethodTap: () =>
                              _pickPaymentMethod(isUrdu, settings),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isUrdu ? 'ادائیگی کی تفصیلات' : 'Payment Summary',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: Responsive.fontSize(context, 16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ConfirmPaymentSummary(booking: displayBooking),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 10),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      height: Responsive.buttonHeight(context),
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: uiState.isSubmitting
                            ? null
                            : () async {
                                final user =
                                    ref.read(firebaseUserProvider).value;
                                if (user == null) return;
                                ref
                                    .read(_confirmBookingUiProvider.notifier)
                                    .setSubmitting(true);
                                try {
                                  final currentUi =
                                      ref.read(_confirmBookingUiProvider);
                                  final clientName =
                                      (userProfile?.name != null &&
                                              userProfile!.name!
                                                  .trim()
                                                  .isNotEmpty)
                                          ? userProfile.name!.trim()
                                          : 'Client';
                                  final clientPhone =
                                      userProfile?.phone ??
                                          user.phoneNumber ??
                                          '';
                                  final isJobSource =
                                      baseBooking.source == 'job' &&
                                          baseBooking.jobId != null &&
                                          baseBooking.bidId != null &&
                                          baseBooking.workerId != null;
                                  final bookingSvc =
                                      ref.read(bookingServiceProvider);
                                  final res = isJobSource
                                      ? await bookingSvc
                                          .acceptBidAndCreateBookingTransaction(
                                          clientId: user.uid,
                                          clientName: clientName,
                                          clientPhone: clientPhone,
                                          jobId: baseBooking.jobId!,
                                          bidId: baseBooking.bidId!,
                                          workerId: baseBooking.workerId!,
                                          workerName: baseBooking.workerName,
                                          categoryId: baseBooking.service,
                                          serviceTitle: baseBooking.service,
                                          scheduledAt: currentUi.scheduledAt,
                                          dateLabel: displayBooking.dateTime,
                                          timeLabel: _formatTimeLabel(
                                              currentUi.scheduledAt),
                                          addressObj: defaultAddr,
                                          fallbackAddressText: effectiveAddress,
                                          serviceCharge:
                                              baseBooking.serviceCharge,
                                          platformFee: platformFee,
                                          paymentMethod: currentUi.paymentKey,
                                        )
                                      : await bookingSvc
                                          .createDirectBookingTransaction(
                                          clientId: user.uid,
                                          clientName: clientName,
                                          clientPhone: clientPhone,
                                          workerId: baseBooking.workerId,
                                          workerName: baseBooking.workerName,
                                          categoryId: baseBooking.service,
                                          serviceTitle: baseBooking.service,
                                          scheduledAt: currentUi.scheduledAt,
                                          dateLabel: displayBooking.dateTime,
                                          timeLabel: _formatTimeLabel(
                                              currentUi.scheduledAt),
                                          addressObj: defaultAddr,
                                          fallbackAddressText: effectiveAddress,
                                          serviceCharge:
                                              baseBooking.serviceCharge,
                                          platformFee: platformFee,
                                          paymentMethod: currentUi.paymentKey,
                                        );

                                  if (!context.mounted) return;
                                  Navigator.of(context, rootNavigator: true)
                                      .pushNamed(
                                    AppRoutes.clientBookingSuccess,
                                    arguments: displayBooking.copyWith(
                                      bookingId: res.bookingId,
                                      bookingNumber: res.bookingNumber,
                                      bookingStatus:
                                          isJobSource ? 'accepted' : 'requested',
                                    ),
                                  );
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst('Exception: ', ''),
                                        ),
                                        backgroundColor: Colors.red.shade700,
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    ref
                                        .read(_confirmBookingUiProvider.notifier)
                                        .setSubmitting(false);
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: uiState.isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.2,
                                ),
                              )
                            : Text(
                                strings.isUrdu
                                    ? 'بکنگ کی تصدیق کریں'
                                    : 'Confirm Booking',
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 15),
                                  fontWeight: FontWeight.w600,
                                ),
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
