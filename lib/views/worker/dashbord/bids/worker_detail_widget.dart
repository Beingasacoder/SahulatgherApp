import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/viewmodels/booking/bid_provider.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/image_picker_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/bids/worker_detail_screen.dart';

class WorkerBookingDetailScreen extends ConsumerWidget {
  const WorkerBookingDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(workerBookingDetailProvider);
    final strings = ref.watch(appStringsProvider);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: WorkerBookingHeader(
                      onBack: () => Navigator.maybePop(context),
                    ),
                  ),

                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(horizontalPadding),
                      children: [
                        WorkerBookingCustomerCard(
                          booking: booking,
                          onCall: () {
                            final urduCust = booking.urduCustomerName?.trim();
                            final customerName = (strings.isUrdu &&
                                    urduCust != null &&
                                    urduCust.isNotEmpty)
                                ? urduCust
                                : booking.customerName;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  strings.isUrdu
                                      ? '$customerName (${booking.customerPhone}) کو کال ملائی جا رہی ہے...'
                                      : 'Calling $customerName (${booking.customerPhone})...',
                                ),
                              ),
                            );
                          },
                          onChat: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.workerChat,
                            );
                          },
                        ),

                        const SizedBox(height: 14),

                        WorkerBookingInfoCard(booking: booking),

                        const SizedBox(height: 22),

                        WorkerBookingTimeline(items: booking.timeline),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.only(
                      left: horizontalPadding,
                      right: horizontalPadding,
                      bottom: 16,
                      top: 8,
                    ),
                    child: WorkerBookingBottomActions(
                      onUploadPhoto: () async {
                        final file = await ImagePickerHelper.pickImageWithDialog(context);
                        if (file != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                strings.isUrdu
                                    ? 'کام کی تصویر کامیابی کے ساتھ اپلوڈ ہو گئی!'
                                    : 'Work photo uploaded successfully!',
                              ),
                              backgroundColor: AppColors.green,
                            ),
                          );
                        }
                      },
                      onMarkArrived: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.workerJobComplete,
                        );
                      },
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
