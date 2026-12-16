import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/booking_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_change_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking/booking_change_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/booking_nav_widget/booking_change.dart';

final _changeBookingWorkerProvider =
    StreamProvider.autoDispose.family<WorkerModel?, String>((ref, workerId) {
  if (workerId.isEmpty) return Stream.value(null);
  return ref.read(workerServiceProvider).workerStream(workerId);
});

class BookingChangeScreen extends ConsumerWidget {
  const BookingChangeScreen({super.key});

  String _formatDate(DateTime date, bool isUrdu) {
    const englishMonths = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const urduMonths = [
      'جنوری',
      'فروری',
      'مارچ',
      'اپریل',
      'مئی',
      'جون',
      'جولائی',
      'اگست',
      'ستمبر',
      'اکتوبر',
      'نومبر',
      'دسمبر',
    ];

    final monthName = isUrdu
        ? urduMonths[date.month - 1]
        : englishMonths[date.month - 1];

    return '${date.day} $monthName ${date.year}';
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref,
    DateTime? currentDate,
  ) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: currentDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      ref.read(bookingChangeProvider.notifier).selectDate(selected);
    }
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    TimeOfDay? currentTime,
  ) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: currentTime ?? TimeOfDay.now(),
    );

    if (selected != null) {
      ref.read(bookingChangeProvider.notifier).selectTime(selected);
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    BookingChangeState state,
    bool isUrdu,
    String? bookingId,
  ) async {
    final user = ref.read(firebaseUserProvider).value;

    if (state.cancelSelected) {
      final reasons = isUrdu ? urduCancellationReasons : cancellationReasons;
      final reasonText =
          (state.selectedReason >= 0 && state.selectedReason < reasons.length)
              ? reasons[state.selectedReason]
              : 'Client cancelled';

      if (bookingId != null && bookingId.isNotEmpty && user != null) {
        try {
          await ref.read(bookingServiceProvider).cancelBookingByClient(
                bookingId: bookingId,
                clientId: user.uid,
                reason: reasonText,
              );
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(e.toString().replaceFirst('Exception: ', '')),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
          return;
        }
      }
      if (!context.mounted) return;
      _showMessage(
        context,
        isUrdu
            ? 'بکنگ منسوخ کر دی گئی۔'
            : 'Booking cancelled successfully.',
      );
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      return;
    }

    if (state.selectedDate == null || state.selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isUrdu
                ? 'براہ کرم نئی تاریخ اور وقت منتخب کریں۔'
                : 'Please select a new date and time.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final newDt = DateTime(
      state.selectedDate!.year,
      state.selectedDate!.month,
      state.selectedDate!.day,
      state.selectedTime!.hour,
      state.selectedTime!.minute,
    );

    if (bookingId != null && bookingId.isNotEmpty && user != null) {
      final booking = await ref.read(bookingServiceProvider).getBooking(bookingId);
      await ref.read(bookingServiceProvider).submitRescheduleRequest(
            bookingId: bookingId,
            newScheduledAt: newDt,
            clientId: user.uid,
            workerId: booking?.workerId,
          );
    }

    if (!context.mounted) return;
    _showMessage(
      context,
      isUrdu
          ? 'ری شیڈول کی درخواست بھیج دی گئی — ورکر کے جواب کا انتظار کریں۔'
          : 'Reschedule request sent — waiting for worker response.',
    );
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final bookingId = routeArgs is String ? routeArgs : null;
    final state = ref.watch(bookingChangeProvider);
    final notifier = ref.read(bookingChangeProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final liveBooking = (bookingId != null && bookingId.isNotEmpty)
        ? ref.watch(singleBookingStreamProvider(bookingId)).value
        : null;
    final workerId = liveBooking?.workerId ?? '';
    final liveWorker = workerId.isNotEmpty
        ? ref.watch(_changeBookingWorkerProvider(workerId)).value
        : null;

    final liveServiceName = liveBooking != null
        ? (liveBooking.serviceTitle.isNotEmpty
            ? liveBooking.serviceTitle
            : liveBooking.service)
        : null;
    final liveStatusText = liveBooking?.rawStatus;
    final liveProviderName = liveWorker?.fullName.isNotEmpty == true
        ? liveWorker!.fullName
        : liveBooking?.workerName;
    final liveProviderPhoto = liveWorker?.photoUrl;
    final liveProviderRole = liveWorker?.primaryCategoryId.isNotEmpty == true
        ? liveWorker!.primaryCategoryId
        : (liveBooking?.service ?? '');
    final liveRating = (liveWorker != null && liveWorker.rating > 0)
        ? liveWorker.rating.toStringAsFixed(1)
        : '0.0';
    final liveSchedDt = liveBooking?.scheduledAt?.toDate();
    final liveBookingDate = liveSchedDt != null
        ? '${_formatDate(liveSchedDt, isUrdu)} • ${_formatTime(TimeOfDay.fromDateTime(liveSchedDt))}'
        : null;

    final selectedDate = state.selectedDate == null
        ? ''
        : _formatDate(state.selectedDate!, isUrdu);

    final selectedTime = state.selectedTime == null
        ? ''
        : _formatTime(state.selectedTime!);

    final reasons = isUrdu ? urduCancellationReasons : cancellationReasons;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          isUrdu ? 'بکنگ تبدیل کریں' : 'Change Booking',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                Responsive.horizontalPadding(context),
                14,
                Responsive.horizontalPadding(context),
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookingSummaryCard(
                    serviceName: liveServiceName,
                    statusText: liveStatusText,
                    providerName: liveProviderName,
                    providerPhotoUrl: liveProviderPhoto,
                    providerRole: liveProviderRole,
                    providerRating: liveRating,
                    bookingDate: liveBookingDate,
                    onTap: () {
                      if (liveBooking?.jobId != null &&
                          liveBooking!.jobId!.isNotEmpty) {
                        Navigator.of(context).pushNamed(
                          AppRoutes.clientJobDetail,
                          arguments: liveBooking.jobId,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  BookingModeToggle(
                    cancelSelected: state.cancelSelected,
                    onChanged: notifier.changeMode,
                  ),
                  const SizedBox(height: 18),
                  if (state.cancelSelected) ...[
                    Text(
                      isUrdu
                          ? 'منسوخی کی وجہ منتخب کریں:'
                          : 'Select Reason for Cancellation:',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(
                      reasons.length,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CancellationReasonTile(
                          label: reasons[index],
                          selected: state.selectedReason == index,
                          onTap: () => notifier.selectReason(index),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const RefundNotice(),
                  ] else ...[
                    Text(
                      isUrdu ? 'نیا شیڈول منتخب کریں' : 'Select New Schedule',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    BookingDateTimeTile(
                      icon: Icons.calendar_today_outlined,
                      label: isUrdu
                          ? 'نئی تاریخ منتخب کریں'
                          : 'Select New Date',
                      value: selectedDate,
                      onTap: () => _pickDate(context, ref, state.selectedDate),
                    ),
                    const SizedBox(height: 12),
                    BookingDateTimeTile(
                      icon: Icons.access_time,
                      label: isUrdu
                          ? 'نیا وقت منتخب کریں'
                          : 'Select New Time',
                      value: selectedTime,
                      onTap: () => _pickTime(context, ref, state.selectedTime),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Responsive.horizontalPadding(context),
            8,
            Responsive.horizontalPadding(context),
            16,
          ),
          child: SizedBox(
            width: double.infinity,
            height: Responsive.buttonHeight(context),
            child: ElevatedButton(
              onPressed: () => _submit(context, ref, state, isUrdu, bookingId),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                state.cancelSelected
                    ? (isUrdu ? 'بکنگ منسوخ کریں' : 'Cancel Booking')
                    : (isUrdu ? 'شیڈول تبدیل کریں' : 'Reschedule Booking'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
