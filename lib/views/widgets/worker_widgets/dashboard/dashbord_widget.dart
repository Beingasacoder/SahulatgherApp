import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/services/bid_repository.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/common/network_photo_gallery.dart';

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
  final int completedCount;
  final int rejectedCount;

  const WorkerBidFilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.pendingCount = 0,
    this.acceptedCount = 0,
    this.completedCount = 0,
    this.rejectedCount = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final filterItems = [
      {
        'label':
            isUrdu ? 'زیر التواء ($pendingCount)' : 'Pending ($pendingCount)',
      },
      {
        'label':
            isUrdu ? 'منظور شدہ ($acceptedCount)' : 'Accepted ($acceptedCount)',
      },
      {
        'label':
            isUrdu ? 'مکمل شدہ ($completedCount)' : 'Completed ($completedCount)',
      },
      {
        'label':
            isUrdu ? 'مسترد شدہ ($rejectedCount)' : 'Rejected ($rejectedCount)',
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
  final Bid bid;
  final VoidCallback onTap;
  final VoidCallback onChat;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onEdit;
  final VoidCallback? onWithdraw;
  final VoidCallback? onViewBooking;

  const WorkerBidCard({
    super.key,
    required this.bid,
    required this.onTap,
    required this.onChat,
    this.onAccept,
    this.onReject,
    this.onEdit,
    this.onWithdraw,
    this.onViewBooking,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final Color badgeColor;
    final String badgeText;

    switch (bid.status) {
      case BidStatus.pending:
        badgeColor = const Color(0xFFF59E0B);
        badgeText = isUrdu ? 'نئی بڈ' : 'New Bid';
        break;
      case BidStatus.shortlisted:
        badgeColor = const Color(0xFF2563EB);
        badgeText = isUrdu ? 'شارٹ لسٹ' : 'Shortlisted';
        break;
      case BidStatus.interview:
        badgeColor = const Color(0xFF7C3AED);
        badgeText = isUrdu ? 'انٹرویو' : 'Interview';
        break;
      case BidStatus.hired:
        badgeColor = const Color(0xFF15803D);
        badgeText = isUrdu ? 'تعینات' : 'Hired';
        break;
      case BidStatus.accepted:
        badgeColor = const Color(0xFF15803D);
        badgeText = isUrdu ? 'منظور شدہ' : 'Accepted';
        break;
      case BidStatus.completed:
        badgeColor = const Color(0xFF0284C7);
        badgeText = isUrdu ? 'مکمل شدہ' : 'Completed';
        break;
      case BidStatus.rejected:
        badgeColor = const Color(0xFFDC2626);
        badgeText = isUrdu ? 'مسترد شدہ' : 'Rejected';
        break;
      case BidStatus.withdrawn:
        badgeColor = const Color(0xFF64748B);
        badgeText = isUrdu ? 'واپس لی گئی' : 'Withdrawn';
        break;
    }

    final initials = bid.clientName.trim().isNotEmpty
        ? bid.clientName
            .trim()
            .split(' ')
            .map((e) => e.isNotEmpty ? e[0] : '')
            .take(2)
            .join()
            .toUpperCase()
        : 'AK';

    // Format submitted time
    final now = DateTime.now();
    final diff = now.difference(bid.createdAt);
    final String timeStr;
    if (diff.inMinutes < 60) {
      timeStr =
          isUrdu ? '${diff.inMinutes} منٹ پہلے' : '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      timeStr = isUrdu ? '${diff.inHours} گھنٹے پہلے' : '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      timeStr = isUrdu ? '${diff.inDays} دن پہلے' : '${diff.inDays}d ago';
    } else {
      timeStr =
          '${bid.createdAt.day}/${bid.createdAt.month}/${bid.createdAt.year}';
    }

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
                          initials,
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
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  bid.clientName,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
                                  ),
                                ),
                              ),
                              if (bid.edited) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  child: Text(
                                    isUrdu ? 'ترمیم شدہ' : 'Edited',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              ],
                            ],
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
                                '4.8 · ${isUrdu ? "تصدیق شدہ" : "Verified"}',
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
                      'Rs ${bid.price}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF15803D),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        ' · ${isUrdu ? "$timeStr جمع کروائی" : "Submitted $timeStr"}',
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
                  bid.message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF475569),
                    height: 1.35,
                  ),
                ),
                if (bid.portfolio.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  NetworkPhotoGallery(urls: bid.portfolio, itemSize: 64),
                ],

                // Action Buttons for Pending Bids
                if (bid.status == BidStatus.pending) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (onEdit != null) ...[
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: onEdit,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Text(
                                isUrdu ? 'ترمیم کریں' : 'Edit',
                                style: const TextStyle(
                                  color: Color(0xFF1E3A5F),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                      ] else if (onAccept != null) ...[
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
                      ],
                      if (onWithdraw != null) ...[
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: onWithdraw,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Text(
                                isUrdu ? 'واپس لیں' : 'Withdraw',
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
                      ] else if (onReject != null) ...[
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
                      ],
                    ],
                  ),
                ] else if (bid.status == BidStatus.accepted &&
                    onViewBooking != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onViewBooking,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              isUrdu ? 'بکنگ دیکھیں' : 'View Booking',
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
