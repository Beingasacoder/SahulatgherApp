import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/booking/booking_change_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

class BookingSummaryCard extends ConsumerWidget {
  final VoidCallback? onTap;
  final String? serviceName;
  final String? statusText;
  final String? providerName;
  final String? providerPhotoUrl;
  final String? providerRole;
  final String? providerRating;
  final String? bookingDate;

  const BookingSummaryCard({
    super.key,
    this.onTap,
    this.serviceName,
    this.statusText,
    this.providerName,
    this.providerPhotoUrl,
    this.providerRole,
    this.providerRating,
    this.bookingDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final booking = bookingChangeData;

    final effectiveServiceName = serviceName ??
        (isUrdu ? booking.urduServiceName : booking.serviceName);
    final effectiveStatusText =
        statusText ?? (isUrdu ? booking.urduStatus : booking.status);
    final effectiveProviderName = providerName ??
        (isUrdu ? booking.urduProviderName : booking.providerName);
    final effectiveRoleText = providerRole ??
        (isUrdu ? booking.urduProviderRole : booking.providerRole);
    final effectiveRating = providerRating ?? booking.providerRating;
    final effectiveDateText = bookingDate ??
        (isUrdu ? booking.urduBookingDate : booking.bookingDate);

    final parts = effectiveProviderName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    final initials = parts.isEmpty
        ? booking.providerInitials
        : (parts.length == 1
            ? parts.first[0].toUpperCase()
            : '${parts.first[0]}${parts.last[0]}'.toUpperCase());

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    effectiveServiceName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    effectiveStatusText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.navy,
                  backgroundImage: (providerPhotoUrl != null &&
                          providerPhotoUrl!.isNotEmpty)
                      ? NetworkImage(providerPhotoUrl!)
                      : null,
                  child: (providerPhotoUrl == null ||
                          providerPhotoUrl!.isEmpty)
                      ? Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        effectiveProviderName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '★ $effectiveRating · $effectiveRoleText',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1, color: Color(0xFFECEFF2)),
            ),
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 16,
                  color: AppColors.navy,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    effectiveDateText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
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

class BookingModeToggle extends ConsumerWidget {
  final bool cancelSelected;
  final ValueChanged<bool> onChanged;

  const BookingModeToggle({
    super.key,
    required this.cancelSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9ECEF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleItem(
              label: isUrdu ? 'وقت بدلیں' : 'Reschedule',
              selected: !cancelSelected,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ToggleItem(
              label: isUrdu ? 'کینسل کریں' : 'Cancel Booking',
              selected: cancelSelected,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: selected ? Border.all(color: AppColors.border) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.navy : AppColors.textGrey,
          ),
        ),
      ),
    );
  }
}

class CancellationReasonTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CancellationReasonTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.green : AppColors.textGrey,
                  width: 1.8,
                ),
              ),
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.navy,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RefundNotice extends ConsumerWidget {
  const RefundNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF2D9A0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: Color(0xFFB7791F),
              ),
              const SizedBox(width: 6),
              Text(
                isUrdu ? 'رقم واپسی کا نوٹس:' : 'Refund Notice:',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB7791F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            isUrdu
                ? 'مکمل رقم واپسی حاصل کرنے کے لیے بکنگ سے کم از کم 24 گھنٹے پہلے منسوخ کریں۔'
                : 'Cancel at least 24 hours before the booking to receive a full refund.',
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: Color(0xFF7A5A1E),
            ),
          ),
        ],
      ),
    );
  }
}

class BookingDateTimeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const BookingDateTimeTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.navy, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value.isEmpty ? label : value,
                style: const TextStyle(fontSize: 14, color: AppColors.navy),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.border),
    boxShadow: const [
      BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 2)),
    ],
  );
}
