import 'package:flutter/material.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/profile_nav/recipet_mode.dart';
import 'package:sahulatgher/theme/app_color.dart';

class ReceiptBookingCard extends StatelessWidget {
  final ReceiptModel receipt;

  const ReceiptBookingCard({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Booking ID',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: AppColors.navy,
                  ),
                ),
                Flexible(
                  child: Text(
                    receipt.bookingId,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.orange,
                    ),
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            ReceiptKeyValueRow(
              label: 'Date',
              value: receipt.date,
              valueBold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class ReceiptWorkerCard extends StatelessWidget {
  final ReceiptModel receipt;

  const ReceiptWorkerCard({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.navy,
                shape: BoxShape.circle,
              ),
              child: Text(
                receipt.workerInitials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receipt.workerName,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    receipt.profession,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF0E4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Paid',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.green,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.check, size: 14, color: AppColors.green),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReceiptKeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final bool valueBold;
  final Color? labelColor;
  final Color? valueColor;

  const ReceiptKeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.valueBold = false,
    this.labelColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: labelColor ?? AppColors.textGrey,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
            color:
                valueColor ?? (valueBold ? AppColors.navy : AppColors.textGrey),
          ),
        ),
      ],
    );
  }
}

class ReceiptDetailsCard extends StatelessWidget {
  final ReceiptModel receipt;

  const ReceiptDetailsCard({super.key, required this.receipt});

  String formatAmount(int amount) {
    return 'Rs ${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Work Details',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontSize: 19),
            ),
            const SizedBox(height: 16),

            for (final item in receipt.items) ...[
              ReceiptKeyValueRow(
                label: item.name,
                value: formatAmount(item.amount),
                valueBold: true,
                labelColor: AppColors.navy,
              ),
              const SizedBox(height: 14),
            ],

            const Divider(height: 1),
            const SizedBox(height: 14),

            ReceiptKeyValueRow(
              label: 'Subtotal',
              value: formatAmount(receipt.subtotal),
              valueColor: const Color(0xFF2F5F9E),
            ),

            const SizedBox(height: 16),

            ReceiptKeyValueRow(
              label:
                  'Platform fee (${(receipt.platformFeePercentage * 100).toStringAsFixed(0)}%)',
              value: formatAmount(receipt.platformFee),
            ),

            const SizedBox(height: 14),
            const Divider(height: 1, thickness: 1.5),
            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Total Amount',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                Text(
                  formatAmount(receipt.total),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: Text(
                      'Payment Method:',
                      style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                  ),
                  Text(
                    receipt.paymentMethod,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReceiptActionButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;
  final bool isShare;

  const ReceiptActionButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isShare = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Responsive.buttonHeight(context),
      child: ElevatedButton(
        onPressed: onPressed,
        style: isShare
            ? ElevatedButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.border),
              )
            : ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
              ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isShare) ...[
              const Icon(Icons.share, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}
