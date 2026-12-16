import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/booking/bids_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/common/network_photo_gallery.dart';

class AllBidCard extends ConsumerWidget {
  final AllBidModel bid;
  final VoidCallback onTap;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onMessage;

  const AllBidCard({
    super.key,
    required this.bid,
    required this.onTap,
    required this.onAccept,
    required this.onReject,
    required this.onMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final isNew = bid.status == 'New' || bid.status == 'نئی';
    final isAccepted = bid.status == 'Accepted' || bid.status == 'منظور';

    final statusColor = isNew
        ? AppColors.orange
        : isAccepted
        ? AppColors.green
        : Colors.red;

    String statusText = bid.status;
    if (isUrdu) {
      if (bid.status == 'New') statusText = strings.newBids;
      if (bid.status == 'Accepted') statusText = strings.accepted;
      if (bid.status == 'Rejected') statusText = strings.rejected;
    }

    String timeText = bid.time;
    if (isUrdu) {
      if (bid.time == 'Today Evening') timeText = 'آج شام';
      if (bid.time == 'Tomorrow Morning') timeText = 'کل صبح';
      if (bid.time == 'Tomorrow Afternoon') timeText = 'کل دوپہر';
    }

    String descText = bid.description;
    if (isUrdu) {
      if (bid.description.contains('check and repair the wiring')) {
        descText = 'میں آج شام کو آ کر وائرنگ چیک اور مرمت کر سکتا ہوں۔';
      } else if (bid.description.contains('repair the wiring and switchboards')) {
        descText = 'میں کل آ کر وائرنگ اور سوئچ بورڈز درست کر دوں گا۔';
      }
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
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
            // Worker Profile
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.navy,
                  backgroundImage:
                      (bid.photoUrl != null && bid.photoUrl!.isNotEmpty)
                          ? NetworkImage(bid.photoUrl!)
                          : null,
                  child: (bid.photoUrl == null || bid.photoUrl!.isEmpty)
                      ? Text(
                          bid.initial,
                          style:
                              const TextStyle(color: Colors.white, fontSize: 12),
                        )
                      : null,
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
                          color: AppColors.navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '★ ${bid.rating} · ${bid.jobs} ${isUrdu ? 'کام' : 'Jobs'}',
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText,
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Bid Amount and Time
            Wrap(
              spacing: 8,
              runSpacing: 5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  isUrdu ? 'بولی کی رقم:' : 'Bid Amount:',
                  style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
                ),
                Text(
                  isUrdu ? '${bid.amount} روپے' : 'Rs ${bid.amount}',
                  style: const TextStyle(
                    color: AppColors.green,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  timeText,
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Worker Message
            Text(
              descText,
              style: const TextStyle(
                color: AppColors.textGrey,
                fontSize: 12,
                height: 1.5,
              ),
            ),

            if (bid.portfolio.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                isUrdu ? 'کام کے نمونے' : 'Portfolio Samples',
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              NetworkPhotoGallery(urls: bid.portfolio, itemSize: 66),
            ],

            const SizedBox(height: 12),

            // Action Buttons
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 12,
              runSpacing: 5,
              children: [
                TextButton(
                  onPressed: isNew ? onAccept : null,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    isUrdu ? 'قبول کریں' : 'Accept',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: isNew ? onReject : null,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    isUrdu ? 'مسترد کریں' : 'Reject',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: onMessage,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    isUrdu ? 'میسج' : 'Message',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AllBidsHeading extends ConsumerWidget {
  final int count;

  const AllBidsHeading({super.key, required this.count});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        Responsive.horizontalPadding(context),
        14,
        Responsive.horizontalPadding(context),
        10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isUrdu ? 'موصول شدہ بولیاں' : 'Bids Received',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isUrdu ? '$count بولیاں' : '$count Bids',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
