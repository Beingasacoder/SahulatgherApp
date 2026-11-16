
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/booking_nav_model/job_detail.dart';
import 'package:sahulatgher/theme/app_color.dart';

class JobInfoCard extends ConsumerWidget {
  final JobDetailsModel job;

  const JobInfoCard({super.key, required this.job});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final title = isUrdu ? 'گھر کی مکمل وائرنگ' : job.title;
    final status = isUrdu ? 'زیر التواء' : job.status;
    final postedTime = isUrdu ? 'پوسٹ کیا گیا: 2 گھنٹے پہلے' : job.postedTime;
    final description = isUrdu
        ? '3 کمروں اور کچن کی مکمل وائرنگ درکار ہے۔ نئے بورڈ لگانے ہیں اور شارٹ سرکٹ کا مسئلہ حل کرنا ہے۔ کام جلد از جلد شروع ہونا چاہیے۔'
        : job.description;
    final budget = isUrdu ? '3,000 – 4,000 روپے' : job.budget;
    final location = isUrdu ? 'ڈی ایچ اے فیز 5، لاہور' : job.location;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: jobCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1685D5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  postedTime,
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 21),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF202020),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textGrey,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          JobDetailInfoRow(
            icon: Icons.attach_money,
            iconColor: AppColors.orange,
            title: isUrdu ? 'تخمینی بجٹ' : 'Estimated Budget',
            value: budget,
          ),
          const SizedBox(height: 15),
          JobDetailInfoRow(
            icon: Icons.location_on_outlined,
            iconColor: AppColors.navy,
            title: strings.location,
            value: location,
          ),
        ],
      ),
    );
  }
}

class JobDetailInfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  const JobDetailInfoRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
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

class JobBidsHeading extends ConsumerWidget {
  final int bidCount;

  const JobBidsHeading({super.key, required this.bidCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          isUrdu ? 'موصول شدہ بولیاں' : 'Bids Received',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            isUrdu ? '$bidCount بولیاں' : '$bidCount Bids',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class JobBidCard extends ConsumerWidget {
  final JobBidModel bid;

  const JobBidCard({super.key, required this.bid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    String timeText = bid.time;
    if (isUrdu) {
      if (bid.time == 'Today Evening') timeText = 'آج شام';
      if (bid.time == 'Tomorrow Morning') timeText = 'کل صبح';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: jobCardDecoration(),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFF0F4F8),
            child: Icon(
              Icons.person_outline,
              color: AppColors.navy,
              size: 20,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bid.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.orange,
                      size: 13,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        '${bid.rating} (${bid.jobs} ${isUrdu ? 'کام' : 'Jobs'})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isUrdu ? '${bid.price} روپے' : 'Rs ${bid.price}',
                style: const TextStyle(
                  color: AppColors.orange,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                timeText,
                style: const TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ViewAllBidsButton extends ConsumerWidget {
  final VoidCallback onTap;
  final int bidCount;

  const ViewAllBidsButton({
    super.key,
    required this.onTap,
    required this.bidCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return SizedBox(
      width: double.infinity,
      height: Responsive.buttonHeight(context),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Text(
          strings.isUrdu
              ? 'تمام بولیاں دیکھیں ($bidCount)'
              : 'View All Bids ($bidCount)',
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}

BoxDecoration jobCardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: AppColors.border),
    boxShadow: const [
      BoxShadow(
        color: Color(0x10000000),
        blurRadius: 3,
        offset: Offset(0, 2),
      ),
    ],
  );
}
