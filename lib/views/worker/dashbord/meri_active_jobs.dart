import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/booking/booking_viewmodel.dart';

final _clientPhotoProvider =
    FutureProvider.autoDispose.family<String?, String>((ref, clientId) async {
  if (clientId.isEmpty) return null;
  try {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(clientId)
        .get();
    final data = doc.data();
    return (data?['photoUrl'] as String?) ??
        (data?['profilePicUrl'] as String?);
  } catch (_) {
    return null;
  }
});

class MeriActiveJobsScreen extends ConsumerWidget {
  const MeriActiveJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(workerBookingsProvider);
    final isUrdu = ref.watch(appStringsProvider).isUrdu;
    final hPad = Responsive.horizontalPadding(context);

    const activeStatuses = {
      'requested',
      'accepted',
      'confirmed',
      'onTheWay',
      'arrived',
      'inProgress',
      'active',
      'assigned',
    };

    final activeBookings = (bookingsAsync.value ?? const <BookingModel>[])
        .where((b) => activeStatuses.contains(b.rawStatus))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.splashBackground,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          isUrdu ? 'میری فعال جابز' : 'My Active Jobs',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: bookingsAsync.isLoading && activeBookings.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : activeBookings.isEmpty
                    ? Center(
                        child: Text(
                          isUrdu
                              ? 'ابھی کوئی فعال بکنگ نہیں ہے'
                              : 'No active jobs right now',
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textGrey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.all(hPad),
                        itemCount: activeBookings.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          return _ActiveBookingCard(
                            booking: activeBookings[index],
                          );
                        },
                      ),
          ),
        ),
      ),
    );
  }
}

class _ActiveBookingCard extends ConsumerWidget {
  final BookingModel booking;

  const _ActiveBookingCard({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUrdu = ref.watch(appStringsProvider).isUrdu;
    final isInProgress = booking.rawStatus == 'inProgress' ||
        booking.rawStatus == 'onTheWay' ||
        booking.rawStatus == 'arrived';

    final clientName = (booking.clientName != null &&
            booking.clientName!.trim().isNotEmpty)
        ? booking.clientName!.trim()
        : 'Client';
    final parts = clientName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final initials = parts.isEmpty
        ? 'C'
        : (parts.length >= 2
            ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
            : parts[0].substring(0, 1).toUpperCase());

    final clientPhoto =
        ref.watch(_clientPhotoProvider(booking.clientId)).value;
    final serviceTitle = booking.serviceTitle.isNotEmpty
        ? booking.serviceTitle
        : (booking.service.isNotEmpty ? booking.service : 'Service');
    final scheduleText = [booking.date, booking.time]
        .where((s) => s.trim().isNotEmpty)
        .join(', ');

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.workerBookingDetail,
          arguments: booking.id,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.navy.withValues(alpha: 0.12),
                  backgroundImage:
                      (clientPhoto != null && clientPhoto.isNotEmpty)
                          ? NetworkImage(clientPhoto)
                          : null,
                  child: (clientPhoto == null || clientPhoto.isEmpty)
                      ? Text(
                          initials,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    clientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                if (isInProgress)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isUrdu ? 'ابھی چل رہا ہے' : 'In Progress',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFE8803A),
                      ),
                    ),
                  )
                else
                  Text(
                    isUrdu ? 'طے شدہ کام' : 'Scheduled',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
              ],
            ),
            const Divider(height: 18, color: Color(0xFFF1F5F9)),
            Text(
              serviceTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    booking.address.isNotEmpty
                        ? booking.address
                        : (isUrdu ? 'لاہور، پاکستان' : 'Lahore, Pakistan'),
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
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(
                  Icons.access_time_outlined,
                  size: 16,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 6),
                Text(
                  scheduleText.isNotEmpty
                      ? scheduleText
                      : (isUrdu ? 'طے شدہ وقت' : 'Scheduled'),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.workerBookingDetail,
                        arguments: booking.id,
                      );
                    },
                    icon: const Icon(Icons.near_me_outlined, size: 17),
                    label: Text(
                      isUrdu ? 'راستہ' : 'Directions',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navy,
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: ElevatedButton(
                    onPressed: () {
                      if (booking.rawStatus == 'requested') {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.workerBookingDetail,
                          arguments: booking.id,
                        );
                      } else {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.workerJobComplete,
                          arguments: booking.id,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      isUrdu ? 'مکمل' : 'Complete',
                      style: const TextStyle(fontWeight: FontWeight.w700),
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
