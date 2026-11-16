
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/booking_nav_model/my_booking_model.dart';
import 'package:sahulatgher/theme/app_color.dart';


class BookingFilterTab extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const BookingFilterTab({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.wp(context, 4),
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.green : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected ? AppColors.green : AppColors.border,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textGrey,
            fontSize: Responsive.fontSize(context, 12),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class BookingCard extends ConsumerWidget {
  final MyBookingModel booking;
  final VoidCallback onTap;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final isPending = booking.status == 'Pending';

    final title = isUrdu ? booking.urduTitle : booking.title;
    final status = isUrdu ? booking.urduStatus : booking.status;
    final dateText = isUrdu
        ? '${booking.urduDate} · ${booking.time}'
        : '${booking.date} · ${booking.time}';
    final locationText = isUrdu ? booking.urduLocation : booking.location;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 3,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: Responsive.fontSize(context, 16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isPending
                        ? const Color(0xFFFFF3DE)
                        : const Color(0xFFE4F5EB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: isPending
                          ? const Color(0xFFEF9200)
                          : AppColors.green,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const CircleAvatar(
                  radius: 12,
                  backgroundColor: Color(0xFFDCE1E8),
                  child: Icon(
                    Icons.person,
                    size: 15,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    booking.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            _BookingInfoRow(
              icon: Icons.calendar_today_outlined,
              text: dateText,
            ),
            const SizedBox(height: 7),
            _BookingInfoRow(
              icon: Icons.location_on_outlined,
              text: locationText,
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BookingInfoRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: AppColors.textGrey,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 12),
              color: AppColors.textGrey,
            ),
          ),
        ),
      ],
    );
  }
}
