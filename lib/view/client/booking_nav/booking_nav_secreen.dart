import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/Providers/booking_nav_provider/booking_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/booking_nav_widget/my_booking_nav.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(myBookingProvider);
    final bookings = ref.watch(filteredBookingsProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,

        title: Text(
          strings.myBookings,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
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
                const SizedBox(height: 8),

                // Filter Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.horizontalPadding(context),
                  ),
                  child: Row(
                    children: [
                      BookingFilterTab(
                        title: strings.tabUpcoming,
                        isSelected: selectedTab == 0,
                        onTap: () =>
                            ref.read(myBookingProvider.notifier).changeTab(0),
                      ),
                      const SizedBox(width: 7),
                      BookingFilterTab(
                        title: strings.tabInProgress,
                        isSelected: selectedTab == 1,
                        onTap: () =>
                            ref.read(myBookingProvider.notifier).changeTab(1),
                      ),
                      const SizedBox(width: 7),
                      BookingFilterTab(
                        title: strings.tabAll,
                        isSelected: selectedTab == 2,
                        onTap: () =>
                            ref.read(myBookingProvider.notifier).changeTab(2),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Booking List
                Expanded(
                  child: bookings.isEmpty
                      ? Center(
                          child: Text(
                            strings.noBookingsFound,
                            style: const TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.horizontalPadding(context),
                            vertical: 2,
                          ),
                          itemCount: bookings.length,
                          itemBuilder: (context, index) {
                            final booking = bookings[index];

                            return BookingCard(
                              booking: booking,
                              onTap: () {
                                Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.clientJobDetail);
                              },
                            );
                          },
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
