
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking_success.dart';
import 'package:sahulatgher/theme/app_color.dart';

class BookingSuccessHeader extends ConsumerWidget {
  final BookingSuccessModel booking;

  const BookingSuccessHeader({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        Responsive.horizontalPadding(context),
        30,
        Responsive.horizontalPadding(context),
        28,
      ),
      color: AppColors.navy,
      child: Column(
        children: [
          Container(
            width: Responsive.wp(context, 22),
            height: Responsive.wp(context, 22),
            constraints: const BoxConstraints(
              maxWidth: 90,
              maxHeight: 90,
              minWidth: 70,
              minHeight: 70,
            ),
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 44,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isUrdu ? 'بکنگ کی تصدیق ہو گئی!' : 'Booking Confirmed!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: Responsive.fontSize(context, 22),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isUrdu
                ? 'آپ کا آرڈر موصول ہو گیا ہے اور کاریگر جلد آپ سے رابطہ کرے گا۔'
                : booking.message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF9FC4E4),
              fontSize: Responsive.fontSize(context, 13),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class BookingIdCard extends ConsumerWidget {
  final String bookingId;

  const BookingIdCard({
    super.key,
    required this.bookingId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Responsive.wp(context, 4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.isUrdu ? 'بکنگ آئی ڈی' : 'Booking ID',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: Responsive.fontSize(context, 15),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            bookingId,
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: Responsive.fontSize(context, 13),
            ),
          ),
        ],
      ),
    );
  }
}
