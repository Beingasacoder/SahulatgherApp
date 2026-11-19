
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/models/worker_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/worker_detail_widget.dart';

class WorkerDetailScreen extends ConsumerWidget {
  final WorkerDetailModel? worker;

  const WorkerDetailScreen({super.key, this.worker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final hPad = Responsive.horizontalPadding(context);

    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    WorkerDetailModel activeWorker = workerDetail;
    if (worker != null) {
      activeWorker = worker!;
    } else if (routeArgs is WorkerDetailModel) {
      activeWorker = routeArgs;
    } else if (routeArgs is ElectricianModel) {
      activeWorker = WorkerDetailModel.fromElectrician(routeArgs);
    }

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        top: false,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Header
                        WorkerProfileHeader(
                          worker: activeWorker,
                          onBack: () => Navigator.pop(context),
                          onShare: () {},
                        ),

                        // Worker Statistics
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: hPad,
                            vertical: 20,
                          ),
                          child: WorkerStats(worker: activeWorker),
                        ),

                        // Price Card
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: WorkerPriceCard(price: activeWorker.price),
                        ),

                        const SizedBox(height: 24),

                        // Reviews Heading
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: Text(
                            strings.customerReviews,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                        ),

                        const SizedBox(height: 13),

                        // Review
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: WorkerReviewCard(review: activeWorker.review),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // Fixed Bottom Booking Button
                Container(
                  padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 10),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: Responsive.buttonHeight(context),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamed(
                            AppRoutes.clientConfirmBooking,
                            arguments: ConfirmBookingModel(
                              workerName: activeWorker.name,
                              workerInitials: activeWorker.initials,
                              service: activeWorker.profession,
                              dateTime: strings.isUrdu
                                  ? 'آج · فوری دستیاب'
                                  : 'Today · Available Now',
                              address: strings.isUrdu
                                  ? 'آپ کا پتہ'
                                  : 'Your Address',
                              paymentMethod: strings.isUrdu
                                  ? 'کام مکمل ہونے پر نقد (Cash)'
                                  : 'Cash on completion',
                              serviceCharge: int.tryParse(
                                      activeWorker.price.replaceAll(
                                          RegExp(r'[^0-9]'), '')) ??
                                  800,
                              platformFee: 50,
                            ),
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
                          strings.bookNow,
                          style: const TextStyle(
                            fontSize: 15,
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
