import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking_success.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/booking/book_tracking_provider.dart';
import 'package:sahulatgher/views/widgets/booking_success.dart';

class BookingSuccessScreen extends ConsumerWidget {
  final ConfirmBookingModel? booking;

  const BookingSuccessScreen({super.key, this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hPad = Responsive.horizontalPadding(context);
    final strings = ref.watch(appStringsProvider);

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final effectiveBooking = booking ??
        (routeArgs is ConfirmBookingModel ? routeArgs : null);

    final workerName =
        effectiveBooking?.workerName ?? bookingSuccessData.workerName;
    final bookingId = bookingSuccessData.bookingId;

    final displayBooking = BookingSuccessModel(
      workerName: workerName,
      dateTime: effectiveBooking?.dateTime ?? bookingSuccessData.dateTime,
      bookingId: bookingId,
      message: strings.isUrdu
          ? '$workerName کی بکنگ کنفرم ہو چکی ہے۔ کاریگر جلد آپ کے پتے پر پہنچ جائے گا۔'
          : 'Your booking is confirmed. $workerName is scheduled to arrive shortly.',
    );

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
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Success Header
                        BookingSuccessHeader(booking: displayBooking),

                        const SizedBox(height: 22),

                        // Booking ID
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: BookingIdCard(
                            bookingId: bookingId,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Track Booking Button
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: SizedBox(
                            width: double.infinity,
                            height: Responsive.buttonHeight(context),
                            child: ElevatedButton(
                              onPressed: () {
                                if (effectiveBooking != null) {
                                  ref
                                      .read(bookTrackingProvider.notifier)
                                      .setWorker(
                                        name: effectiveBooking.workerName,
                                        category: effectiveBooking.service,
                                      );
                                }
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.clientBookTracking,
                                  arguments: bookingId,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                strings.trackWorker,
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 15),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Back to Home Button
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: SizedBox(
                            width: double.infinity,
                            height: Responsive.buttonHeight(context),
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AppRoutes.clientMainShell,
                                  (route) => false,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.navy,
                                side: const BorderSide(color: AppColors.navy),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                strings.isUrdu
                                    ? 'ہوم پر واپس جائیں'
                                    : 'Back to Home',
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 15),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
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
