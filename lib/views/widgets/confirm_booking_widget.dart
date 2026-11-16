
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/confim_booking.dart';
import 'package:sahulatgher/theme/app_color.dart';

class ConfirmWorkerCard extends StatelessWidget {
  final ConfirmBookingModel booking;

  const ConfirmWorkerCard({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return _BookingCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: Responsive.wp(context, 6),
            backgroundColor: AppColors.navy,
            child: Text(
              booking.workerInitials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.workerName,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 16),
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  booking.service,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 13),
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.verified,
            color: AppColors.green,
            size: 21,
          ),
        ],
      ),
    );
  }
}

class ConfirmBookingDetails extends ConsumerWidget {
  final ConfirmBookingModel booking;

  const ConfirmBookingDetails({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return _BookingCard(
      child: Column(
        children: [
          _DetailItem(
            icon: Icons.calendar_month_outlined,
            title: isUrdu ? 'تاریخ اور وقت' : 'Date & Time',
            value: booking.dateTime,
          ),
          const _DetailDivider(),
          _DetailItem(
            icon: Icons.location_on_outlined,
            title: isUrdu ? 'پتہ' : 'Address',
            value: booking.address,
          ),
          const _DetailDivider(),
          _DetailItem(
            icon: Icons.payments_outlined,
            title: isUrdu ? 'ادائیگی کا طریقہ' : 'Payment Method',
            value: booking.paymentMethod,
          ),
        ],
      ),
    );
  }
}

class ConfirmPaymentSummary extends ConsumerWidget {
  final ConfirmBookingModel booking;

  const ConfirmPaymentSummary({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return _BookingCard(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          _PriceRow(
            title: isUrdu ? 'سروس چارجز' : 'Service Charge',
            amount: booking.serviceCharge,
          ),
          const SizedBox(height: 14),
          _PriceRow(
            title: isUrdu ? 'پلیٹ فارم فیس' : 'Platform Fee',
            amount: booking.platformFee,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(color: AppColors.border, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUrdu ? 'کل رقم' : 'Total Amount',
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 14),
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              Text(
                isUrdu ? '${booking.total} روپے' : 'Rs ${booking.total}',
                style: TextStyle(
                  fontSize: Responsive.fontSize(context, 18),
                  fontWeight: FontWeight.bold,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;

  const _BookingCard({
    required this.child,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Responsive.wp(context, 4)),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.navy,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textGrey,
                  fontSize: Responsive.fontSize(context, 12),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: Responsive.fontSize(context, 14),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailDivider extends StatelessWidget {
  const _DetailDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Divider(
        height: 1,
        color: AppColors.border,
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String title;
  final int amount;

  const _PriceRow({
    required this.title,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.textGrey,
            fontSize: Responsive.fontSize(context, 13),
          ),
        ),
        Text(
          'Rs $amount',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: Responsive.fontSize(context, 14),
          ),
        ),
      ],
    );
  }
}
