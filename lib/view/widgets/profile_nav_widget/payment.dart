import 'package:flutter/material.dart';
import 'package:sahulatgher/model/profile_nav/payment_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/theme.dart';

class PaymentMethodTile extends StatelessWidget {
  final PaymentMethodModel method;
  final bool selected;
  final VoidCallback onTap;

  const PaymentMethodTile({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.greenLight : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? AppColors.green : AppColors.textGrey,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                method.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ),
            if (method.badge != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: method.badgeColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  method.badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            else if (method.icon != null)
              Icon(
                method.icon,
                color: AppColors.textGrey,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}

class PaymentFeeRow extends StatelessWidget {
  final String label;
  final String amount;

  const PaymentFeeRow({
    super.key,
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          amount,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
        ),
      ],
    );
  }
}

class ServiceSummaryCard extends StatelessWidget {
  const ServiceSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.splashBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Service Summary',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF8FB8F0),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bijli Kaam — Wiring Fixing',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Worker: Muhammad Ali  •  Time: 2 Hours',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.splashTagline,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 2,
            color: AppColors.splashLoadingText.withOpacity(0.5),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}