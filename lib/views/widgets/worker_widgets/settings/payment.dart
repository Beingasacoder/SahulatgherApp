import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/models/worker/worker_profile/worker_payment.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerEarningsProfile extends ConsumerWidget {
  final String name;
  final String profession;
  final String? profilePicUrl;
  final VoidCallback? onAvatarTap;
  final String verificationStatus;
  final bool isVerified;
  final VoidCallback? onVerificationTap;

  const WorkerEarningsProfile({
    super.key,
    required this.name,
    required this.profession,
    this.profilePicUrl,
    this.onAvatarTap,
    this.verificationStatus = 'unverified',
    this.isVerified = false,
    this.onVerificationTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final hasPic = profilePicUrl != null && profilePicUrl!.trim().isNotEmpty;

    final bool approved = isVerified ||
        verificationStatus.toLowerCase() == 'verified' ||
        verificationStatus.toLowerCase() == 'approved';
    final bool pending = !approved &&
        (verificationStatus.toLowerCase() == 'submitted' ||
            verificationStatus.toLowerCase() == 'inreview' ||
            verificationStatus.toLowerCase() == 'pending' ||
            verificationStatus.toLowerCase() == 'under_review');
    final bool rejected =
        !approved && !pending && (verificationStatus.toLowerCase() == 'rejected');

    final Color badgeColor = approved
        ? const Color(0xFF10B981)
        : (pending
            ? const Color(0xFFF59E0B)
            : (rejected ? const Color(0xFFEF4444) : const Color(0xFF94A3B8)));

    final String badgeText = approved
        ? (strings.isUrdu ? 'تصدیق شدہ' : 'Verified')
        : (pending
            ? (strings.isUrdu ? 'زیر جائزہ' : 'Under Review')
            : (rejected
                ? (strings.isUrdu ? 'مسترد شدہ' : 'Rejected')
                : (strings.isUrdu ? 'غیر تصدیق شدہ' : 'Not Verified')));

    void handleTap() {
      if (onAvatarTap != null) {
        onAvatarTap?.call();
      } else {
        Navigator.pushNamed(context, AppRoutes.workerProfile);
      }
    }

    return Row(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: handleTap,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                image: hasPic
                    ? DecorationImage(
                        image: NetworkImage(profilePicUrl!.trim()),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: !hasPic
                  ? const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.navy,
                      size: 28,
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: handleTap,
              borderRadius: BorderRadius.circular(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          profession,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Verification Status Pill Badge
                      GestureDetector(
                        onTap: () {
                          if (onVerificationTap != null) {
                            onVerificationTap?.call();
                          } else {
                            Navigator.pushNamed(context, AppRoutes.workerVerification);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: badgeColor.withValues(alpha: 0.6),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                approved
                                    ? Icons.check_circle_rounded
                                    : (pending
                                        ? Icons.access_time_rounded
                                        : (rejected ? Icons.cancel_rounded : Icons.info_outline_rounded)),
                                size: 10,
                                color: badgeColor,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                badgeText,
                                style: TextStyle(
                                  color: badgeColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class WorkerEarningSummaryCards extends ConsumerWidget {
  final String monthlyEarning;
  final String totalEarning;
  final String? availableBalance;
  final String? pendingBalance;

  const WorkerEarningSummaryCards({
    super.key,
    required this.monthlyEarning,
    required this.totalEarning,
    this.availableBalance,
    this.pendingBalance,
  });

  Widget _summaryCard(String title, String amount, {String? subtitle}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFF245171),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFB5C9D8),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (subtitle != null && subtitle.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFFDE68A),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final titlePrimary = availableBalance != null
        ? (strings.isUrdu ? 'دستیاب بیلنس (Available)' : 'Available Balance')
        : (strings.isUrdu ? 'اس مہینے کی کمائی' : "This Month's Earnings");
    final primaryAmount = availableBalance ?? monthlyEarning;

    final titleTotal = strings.isUrdu ? 'کل کمائی (Total)' : 'Total Earnings';

    final pendingSubtitle = (pendingBalance != null && pendingBalance != 'Rs 0')
        ? (strings.isUrdu
            ? 'زیر التواء: $pendingBalance'
            : 'Pending: $pendingBalance')
        : null;

    return Row(
      children: [
        _summaryCard(titlePrimary, primaryAmount, subtitle: pendingSubtitle),
        const SizedBox(width: 14),
        _summaryCard(titleTotal, totalEarning),
      ],
    );
  }
}

class WorkerMonthlyEarningsChart extends ConsumerWidget {
  final List<WorkerEarningMonth> data;
  final String growth;

  const WorkerMonthlyEarningsChart({
    super.key,
    required this.data,
    required this.growth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final chartTitle =
        strings.isUrdu ? 'مہینے کی کمائی' : 'Monthly Earnings';
    final growthText =
        strings.isUrdu ? '+5.9% پچھلے مہینے سے' : '+5.9% from last month';

    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chartTitle,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(painter: _EarningsChartPainter(data)),
          ),
          const SizedBox(height: 14),
          Text(
            growth.isNotEmpty ? growth : growthText,
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _EarningsChartPainter extends CustomPainter {
  final List<WorkerEarningMonth> data;

  _EarningsChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const leftSpace = 30.0;
    const rightSpace = 2.0;
    const topSpace = 15.0;
    const bottomSpace = 22.0;

    final chartWidth = size.width - leftSpace - rightSpace;
    final chartHeight = size.height - topSpace - bottomSpace;

    final double highestAmount = data.fold<double>(
      0.0,
      (prev, el) => el.amount > prev ? el.amount : prev,
    );
    final maxValue = highestAmount > 50000.0 ? highestAmount * 1.15 : 50000.0;

    final gridPaint = Paint()
      ..color = const Color(0xFFE8EDF0)
      ..strokeWidth = 0.8;

    final barPaint = Paint()..color = const Color(0xFF9DBEAD);

    final lastBarPaint = Paint()..color = const Color(0xFF218052);

    const labelStyle = TextStyle(fontSize: 8, color: Color(0xFF87909B));

    const valueStyle = TextStyle(fontSize: 8, color: Color(0xFF7D8993));

    final levels = [0, 15000, 30000, 45000, 50000];

    for (final level in levels) {
      final y = topSpace + chartHeight - (level / maxValue) * chartHeight;

      canvas.drawLine(
        Offset(leftSpace, y),
        Offset(size.width - rightSpace, y),
        gridPaint,
      );

      final text = level == 0 ? '0' : '${level ~/ 1000}k';

      final textPainter = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(canvas, Offset(0, y - 5));
    }

    final slotWidth = chartWidth / data.length;
    final barWidth = slotWidth * 0.56;

    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final barHeight = (item.amount / maxValue) * chartHeight;

      final x = leftSpace + (i * slotWidth) + (slotWidth - barWidth) / 2;

      final y = topSpace + chartHeight - barHeight;

      final rect = Rect.fromLTWH(x, y, barWidth, barHeight);

      canvas.drawRect(rect, i == data.length - 1 ? lastBarPaint : barPaint);

      final valuePainter = TextPainter(
        text: TextSpan(
          text: item.label,
          style: i == data.length - 1
              ? const TextStyle(
                  fontSize: 8,
                  color: AppColors.green,
                  fontWeight: FontWeight.w700,
                )
              : valueStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      valuePainter.paint(
        canvas,
        Offset(x + (barWidth - valuePainter.width) / 2, y - 11),
      );

      final monthPainter = TextPainter(
        text: TextSpan(text: item.month, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      monthPainter.paint(
        canvas,
        Offset(
          x + (barWidth - monthPainter.width) / 2,
          topSpace + chartHeight + 5,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EarningsChartPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}

class WorkerWithdrawButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const WorkerWithdrawButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final buttonText =
        strings.isUrdu ? 'کمائی نکالیں (Withdraw)' : 'Withdraw Earnings';

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          buttonText,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class WorkerRecentPaymentsHeader extends ConsumerWidget {
  final VoidCallback onSeeAll;

  const WorkerRecentPaymentsHeader({super.key, required this.onSeeAll});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final recentText =
        strings.isUrdu ? 'حال ہی کی ادائیگیاں' : 'Recent Payments';
    final seeAllText = strings.isUrdu ? 'سب دیکھیں' : 'View All';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          recentText,
          style: const TextStyle(
            color: Color(0xFF202124),
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        InkWell(
          onTap: onSeeAll,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              seeAllText,
              style: const TextStyle(
                color: AppColors.orange,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class WorkerPaymentCard extends ConsumerWidget {
  final WorkerPaymentModel payment;

  const WorkerPaymentCard({super.key, required this.payment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    final displayTitle = strings.isUrdu && payment.urduTitle != null
        ? payment.urduTitle!
        : payment.title;
    final displayStatus = strings.isUrdu && payment.urduStatus != null
        ? payment.urduStatus!
        : payment.status;
    final displayAmount = strings.isUrdu
        ? '${payment.amount.replaceAll('Rs', '')} روپے'
        : payment.amount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5ED),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.green,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF202124),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  payment.date,
                  style: const TextStyle(
                    color: Color(0xFF87909B),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                displayAmount,
                style: const TextStyle(
                  color: AppColors.green,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                displayStatus,
                style: const TextStyle(
                  color: AppColors.green,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
