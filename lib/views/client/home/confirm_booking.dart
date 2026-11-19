import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';
import 'package:sahulatgher/views/widgets/confirm_booking_widget.dart';

class ConfirmBookingScreen extends ConsumerWidget {
  final ConfirmBookingModel? customBooking;

  const ConfirmBookingScreen({super.key, this.customBooking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hPad = Responsive.horizontalPadding(context);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final booking = customBooking ??
        (routeArgs is ConfirmBookingModel ? routeArgs : null) ??
        confirmBookingData;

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
        actions: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.more_horiz, color: Colors.white),
          ),
        ],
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
                        // Worker Profile
                        ConfirmWorkerCard(booking: booking),

                        const SizedBox(height: 16),

                        // Booking Details
                        ConfirmBookingDetails(booking: booking),

                        const SizedBox(height: 16),

                        // Payment Summary Heading
                        Text(
                          isUrdu ? 'ادائیگی کی تفصیلات' : 'Payment Summary',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: Responsive.fontSize(context, 16),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Payment Summary
                        ConfirmPaymentSummary(booking: booking),
                      ],
                    ),
                  ),
                ),

                // Fixed Bottom Button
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
                        onPressed: () async {
                          // Save real booking to Firestore
                          final bookingVM =
                              ref.read(bookingViewModelProvider.notifier);
                          final clientProfile = ref.read(currentUserProfileProvider).value;
                          final clientName = (clientProfile?.name != null && clientProfile!.name!.trim().isNotEmpty)
                              ? clientProfile.name!.trim()
                              : 'Client';
                          await bookingVM.createBooking(
                            service: booking.service,
                            address: booking.address,
                            date: booking.dateTime,
                            time: '10:00 AM',
                            amount: booking.total.toDouble(),
                            clientName: clientName,
                            workerName: booking.workerName,
                            notes: 'Booked via SahulatGhar App',
                          );

                          if (!context.mounted) return;
                          Navigator.of(context, rootNavigator: true).pushNamed(
                            AppRoutes.clientBookingSuccess,
                            arguments: booking,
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
                          strings.isUrdu ? 'بکنگ کی تصدیق کریں' : 'Confirm Booking',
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
