import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/worker/onboarding/dashboard/worker_big.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerBidsHeader extends ConsumerWidget {
  final bool showBackButton;
  final VoidCallback onBack;
  final VoidCallback? onMore;

  const WorkerBidsHeader({
    super.key,
    required this.showBackButton,
    required this.onBack,
    this.onMore,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Container(
      width: double.infinity,
      color: AppColors.splashBackground,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 8,
        bottom: 12,
        left: 12,
        right: 12,
      ),
      child: Row(
        children: [
          if (showBackButton)
            IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 22,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            )
          else
            const SizedBox(width: 24),
          Expanded(
            child: Center(
              child: Text(
                isUrdu ? 'سہولت' : 'Sahulat',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onMore,
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: Colors.white,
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

class WorkerBidFilterTabs extends ConsumerWidget {
  final int selectedFilter;
  final ValueChanged<int> onFilterChanged;
  final int pendingCount;
  final int acceptedCount;
  final int rejectedCount;

  const WorkerBidFilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.pendingCount = 0,
    this.acceptedCount = 0,
    this.rejectedCount = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final filterItems = [
      {
        'label': isUrdu ? 'زیر التواء ($pendingCount)' : 'Pending ($pendingCount)',
      },
      {
        'label': isUrdu ? 'منظور شدہ ($acceptedCount)' : 'Accepted ($acceptedCount)',
      },
      {
        'label': isUrdu ? 'مسترد شدہ ($rejectedCount)' : 'Rejected ($rejectedCount)',
      },
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(filterItems.length, (index) {
            final isSelected = selectedFilter == index;
            final label = filterItems[index]['label']!;

            return Padding(
              padding: EdgeInsets.only(
                right: index == filterItems.length - 1 ? 0 : 10,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onFilterChanged(index),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF1E3A5F)
                            : const Color(0xFFE2E8F0),
                        width: isSelected ? 1.6 : 1.0,
                      ),
                      boxShadow: isSelected
                          ? const [
                              BoxShadow(
                                color: Color(0x0C000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppColors.navy
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class WorkerBidCard extends ConsumerWidget {
  final WorkerBidModel bid;
  final VoidCallback onTap;
  final VoidCallback onChat;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const WorkerBidCard({
    super.key,
    required this.bid,
    required this.onTap,
    required this.onChat,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final Color badgeColor;
    final String badgeText;

    switch (bid.status) {
      case WorkerBidStatus.newBid:
        badgeColor = const Color(0xFFF59E0B);
        badgeText = isUrdu ? 'نئی بڈ' : 'New Bid';
        break;
      case WorkerBidStatus.accepted:
        badgeColor = const Color(0xFF15803D);
        badgeText = isUrdu ? 'منظور شدہ' : 'Accepted';
        break;
      case WorkerBidStatus.rejected:
        badgeColor = const Color(0xFFDC2626);
        badgeText = isUrdu ? 'مسترد شدہ' : 'Rejected';
        break;
    }

    final displayTime = (isUrdu && bid.urduSubmittedTime != null)
        ? bid.urduSubmittedTime!
        : bid.submittedTime;

    final displayNote = (isUrdu && bid.urduNote != null)
        ? bid.urduNote!
        : bid.note;

    final verifiedText = bid.isVerified
        ? (isUrdu ? 'تصدیق شدہ' : 'Verified')
        : (isUrdu ? 'غیر تصدیق شدہ' : 'Unverified');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Avatar + Name & Rating + Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF1E3A5F),
                      ),
                      child: Center(
                        child: Text(
                          bid.clientInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bid.clientName,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${bid.rating} · $verifiedText',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badgeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Bid Amount & Submitted Time Row
                Row(
                  children: [
                    Text(
                      isUrdu ? 'بڈ کی رقم: ' : 'Bid Amount: ',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      bid.amount,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF15803D),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        ' · $displayTime',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Proposal Note / Quote
                Text(
                  displayNote,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF475569),
                    height: 1.35,
                  ),
                ),

                // Action Buttons for Pending / New Bids
                if (bid.status == WorkerBidStatus.newBid) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onAccept,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              isUrdu ? 'قبول کریں' : 'Accept',
                              style: const TextStyle(
                                color: Color(0xFF15803D),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onReject,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              isUrdu ? 'مسترد کریں' : 'Reject',
                              style: const TextStyle(
                                color: Color(0xFFDC2626),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onChat,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              isUrdu ? 'پیغام' : 'Message',
                              style: const TextStyle(
                                color: Color(0xFFEA580C),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
