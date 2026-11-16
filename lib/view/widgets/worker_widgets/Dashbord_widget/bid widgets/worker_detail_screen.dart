import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/model/Worker/onbording/Dashbord/bids%20modal/worker_booking_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerBookingHeader extends ConsumerWidget {
  final VoidCallback onBack;

  const WorkerBookingHeader({
    super.key,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.navy,
              size: 22,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          Text(
            strings.isUrdu ? 'بکنگ کی تفصیلات #1234' : 'Booking Detail #1234',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.more_horiz,
              color: AppColors.navy,
              size: 24,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class WorkerBookingCustomerCard extends ConsumerWidget {
  final WorkerBookingDetailModel booking;
  final VoidCallback onCall;
  final VoidCallback onChat;

  const WorkerBookingCustomerCard({
    super.key,
    required this.booking,
    required this.onCall,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    final displayCustomer = strings.isUrdu && booking.urduCustomerName != null
        ? booking.urduCustomerName!
        : booking.customerName;
    final displayLocation = strings.isUrdu && booking.urduLocation != null
        ? booking.urduLocation!
        : booking.location;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.client,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayCustomer,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 15,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            displayLocation,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _circleButton(
                icon: Icons.call,
                onPressed: onCall,
              ),
              const SizedBox(width: 8),
              _circleButton(
                icon: Icons.chat_bubble_outline_rounded,
                onPressed: onChat,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WorkerBookingInfoCard extends ConsumerWidget {
  final WorkerBookingDetailModel booking;

  const WorkerBookingInfoCard({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    final displayService = strings.isUrdu && booking.urduService != null
        ? booking.urduService!
        : booking.service;
    final displayScheduled = strings.isUrdu && booking.urduScheduledTime != null
        ? booking.urduScheduledTime!
        : booking.scheduledTime;
    final displayPrice = strings.isUrdu
        ? '${booking.agreedPrice.replaceAll('Rs', '')} روپے'
        : booking.agreedPrice;

    return _card(
      child: Column(
        children: [
          _infoRow(
            strings.isUrdu ? 'سروس:' : 'Service:',
            displayService,
          ),
          _divider(),
          _infoRow(
            strings.isUrdu ? 'مقررہ وقت:' : 'Scheduled Time:',
            displayScheduled,
            valueColor: AppColors.orange,
          ),
          _divider(),
          _infoRow(
            strings.isUrdu ? 'طے شدہ قیمت:' : 'Agreed Price:',
            displayPrice,
            valueColor: AppColors.green,
            valueSize: 16,
          ),
        ],
      ),
    );
  }
}

class WorkerBookingTimeline extends ConsumerWidget {
  final List<WorkerBookingTimelineModel> items;

  const WorkerBookingTimeline({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.isUrdu ? 'اسٹیٹس ٹائم لائن' : 'Status Timeline',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 16),
        ...items.map(
          (item) => _timelineItem(item, strings),
        ),
      ],
    );
  }

  Widget _timelineItem(WorkerBookingTimelineModel item, AppStrings strings) {
    final displayLabel = strings.isUrdu && item.urduLabel != null
        ? item.urduLabel!
        : item.label;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Text(
              item.time,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 3),
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.green,
                ),
              ),
              if (item.hasConnector)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: const Color(0xFFE5E7EB),
                    margin: const EdgeInsets.symmetric(vertical: 3),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: item.hasConnector ? 24 : 8,
              ),
              child: Text(
                displayLabel,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WorkerBookingBottomActions extends ConsumerWidget {
  final VoidCallback onUploadPhoto;
  final VoidCallback onMarkArrived;

  const WorkerBookingBottomActions({
    super.key,
    required this.onUploadPhoto,
    required this.onMarkArrived,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: OutlinedButton(
            onPressed: onUploadPhoto,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.green,
              side: const BorderSide(
                color: AppColors.green,
                width: 1.5,
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.camera_alt_outlined,
                  size: 18,
                  color: AppColors.green,
                ),
                const SizedBox(width: 6),
                Text(
                  strings.isUrdu ? 'تصویر اپلوڈ کریں' : 'Upload Photo',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: ElevatedButton(
            onPressed: onMarkArrived,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              strings.isUrdu ? 'پہنچ گیا ہوں' : 'Mark as Arrived',
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Widget _card({required Widget child}) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: const Color(0xFFE5E7EB),
      ),
    ),
    child: child,
  );
}

Widget _circleButton({
  required IconData icon,
  required VoidCallback onPressed,
}) {
  return Container(
    width: 38,
    height: 38,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0xFFF3F4F6),
    ),
    child: IconButton(
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 18,
        color: AppColors.navy,
      ),
      padding: EdgeInsets.zero,
    ),
  );
}

Widget _infoRow(
  String title,
  String value, {
  Color valueColor = AppColors.navy,
  double valueSize = 13,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF6B7280),
        ),
      ),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: valueSize,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ),
    ],
  );
}

Widget _divider() {
  return const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Divider(
      height: 1,
      color: Color(0xFFF3F4F6),
    ),
  );
}
