import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/home/provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/worker_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/profile_nav_widget/my_booking.dart';

class BusinessBookingsScreen extends ConsumerWidget {
  final VoidCallback? onReceiptTap;
  final VoidCallback? onBookAgainTap;

  const BusinessBookingsScreen({
    super.key,
    this.onReceiptTap,
    this.onBookAgainTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(businessBookingTabProvider);
    final strings = ref.watch(appStringsProvider);

    final bookings = BusinessBookingData.bookings.where((booking) {
      if (selectedTab == 1) return booking.status == 'Completed';
      if (selectedTab == 2) return booking.status == 'Cancelled';
      return true;
    }).toList();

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
                _header(context, strings),

                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context),
                      vertical: 12,
                    ),
                    children: [
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          BookingFilterTab(
                            title: '${strings.tabAll} (32)',
                            selected: selectedTab == 0,
                            onTap: () {
                              ref
                                  .read(businessBookingTabProvider.notifier)
                                  .state = 0;
                            },
                          ),
                          BookingFilterTab(
                            title: '${strings.tabCompleted} (28)',
                            selected: selectedTab == 1,
                            onTap: () {
                              ref
                                  .read(businessBookingTabProvider.notifier)
                                  .state = 1;
                            },
                          ),
                          BookingFilterTab(
                            title: '${strings.tabCancelled} (4)',
                            selected: selectedTab == 2,
                            onTap: () {
                              ref
                                  .read(businessBookingTabProvider.notifier)
                                  .state = 2;
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      if (bookings.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 50),
                          child: Center(
                            child: Text(
                              strings.noBookingsFound,
                              style: const TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                      else
                        ...bookings.map(
                          (booking) => BusinessBookingCard(
                            booking: booking,
                            onReceiptTap: onReceiptTap ??
                                () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.clientReceipt,
                                  );
                                },
                            onBookAgainTap: onBookAgainTap ??
                                () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.clientElectrician,
                                  );
                                },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppStrings strings) {
    return Container(
      height: 48,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back,
              size: 19,
              color: AppColors.navy,
            ),
          ),
          Expanded(
            child: Text(
              strings.myBookings,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ),
          const Icon(
            Icons.more_horiz,
            color: AppColors.navy,
          ),
        ],
      ),
    );
  }
}