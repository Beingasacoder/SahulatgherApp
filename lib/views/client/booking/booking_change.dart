import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/booking/booking_change_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking/booking_change_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/booking_nav_widget/booking_change.dart';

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

  void _submit(BuildContext context, BookingChangeState state, bool isUrdu) {
    if (state.cancelSelected) {
      _showMessage(
        context,
        isUrdu
            ? 'بکنگ منسوخی کی درخواست جمع کر دی گئی۔'
            : 'Booking cancellation request submitted.',
      );
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.of(context).pushReplacementNamed(AppRoutes.clientJobDetail);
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

    _showMessage(
      context,
      isUrdu
          ? 'شیڈول کی تبدیلی کامیابی سے جمع کر دی گئی۔'
          : 'Reschedule request submitted successfully.',
    );
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.clientJobDetail);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookingChangeProvider);
    final notifier = ref.read(bookingChangeProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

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
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.clientJobDetail);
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
              onPressed: () => _submit(context, state, isUrdu),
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
