import 'package:flutter/material.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/profile_nav/payment_status_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/theme.dart';

class EscrowCard extends StatelessWidget {
  final PaymentStatusModel payment;

  const EscrowCard({super.key, required this.payment});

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
          Row(
            children: [
              const Expanded(
                child: Text(
                  'ESCROW SECURITY PAYMENT',
                  style: TextStyle(
                    fontSize: 12.5,
                    letterSpacing: 0.4,
                    color: AppColors.splashTagline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  payment.securityStatus,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            payment.amount,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            payment.description,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.splashTagline,
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentTimeline extends StatelessWidget {
  final PaymentTimelineModel step;
  final bool isLast;

  const PaymentTimeline({super.key, required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final isCurrent = step.state == PaymentStepState.current;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                PaymentTimelineMarker(state: step.state),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: step.state == PaymentStepState.done
                          ? AppColors.green
                          : AppColors.dotInactive,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: isCurrent ? AppColors.orange : AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.subtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 13.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            step.trailing,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class PaymentTimelineMarker extends StatelessWidget {
  final PaymentStepState state;

  const PaymentTimelineMarker({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case PaymentStepState.done:
        return Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: AppColors.green,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 16, color: Colors.white),
        );

      case PaymentStepState.current:
        return Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: AppColors.orange,
            shape: BoxShape.circle,
          ),
        );

      case PaymentStepState.pending:
        return Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface,
            border: Border.all(color: AppColors.textGrey, width: 2),
          ),
        );
    }
  }
}

class PaymentActionButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;
  final bool isDanger;

  const PaymentActionButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Responsive.buttonHeight(context),
      child: ElevatedButton(
        onPressed: onPressed,
        style: isDanger
            ? ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFDECEC),
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withOpacity(0.4)),
              )
            : null,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
