import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/booking/book_tracking.dart';

/// Top Map & ETA Preview Card
class TrackingEtaMapCard extends StatelessWidget {
  final String estimatedTime;
  final double? clientLat;
  final double? clientLng;
  final double? workerLat;
  final double? workerLng;

  const TrackingEtaMapCard({
    super.key,
    required this.estimatedTime,
    this.clientLat,
    this.clientLng,
    this.workerLat,
    this.workerLng,
  });

  @override
  Widget build(BuildContext context) {
    final hasClient =
        clientLat != null && clientLng != null && clientLat != 0 && clientLng != 0;
    final hasWorker =
        workerLat != null && workerLng != null && workerLat != 0 && workerLng != 0;
    final clientPoint =
        hasClient ? LatLng(clientLat!, clientLng!) : const LatLng(31.5204, 74.3587);
    final workerPoint = hasWorker ? LatLng(workerLat!, workerLng!) : null;
    final mapCenter = workerPoint ?? clientPoint;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // ETA Banner Bar
          Consumer(
            builder: (context, ref, _) {
              final strings = ref.watch(appStringsProvider);
              final isUrdu = strings.isUrdu;
              final etaText = isUrdu
                  ? '$estimatedTime میں پہنچیں گے'
                  : 'Arriving in $estimatedTime';

              return Container(
                width: double.infinity,
                color: const Color(0xFFF1F5F9),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.access_time_filled,
                      size: 18,
                      color: Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      etaText,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Real OpenStreetMap Route & Live Pin Preview
          SizedBox(
            height: 165,
            width: double.infinity,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: mapCenter,
                initialZoom: 13.8,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.sahulatgher',
                ),
                if (workerPoint != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [workerPoint, clientPoint],
                        strokeWidth: 4,
                        color: const Color(0xFF16A34A),
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: clientPoint,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.orange,
                        size: 36,
                      ),
                    ),
                    if (workerPoint != null)
                      Marker(
                        point: workerPoint,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: Color(0xFF16A34A),
                          size: 38,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Worker Info Card
class TrackingWorkerCard extends ConsumerWidget {
  final BookingTrackingModel tracking;
  final VoidCallback onChat;

  const TrackingWorkerCard({
    super.key,
    required this.tracking,
    required this.onChat,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final categoryText = isUrdu
        ? tracking.workerUrduCategory
        : tracking.workerCategory;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Worker Avatar Circle
          ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: (tracking.workerImage.startsWith('http://') ||
                    tracking.workerImage.startsWith('https://'))
                ? Image.network(
                    tracking.workerImage,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _buildFallbackAvatar(tracking.workerName),
                  )
                : _buildFallbackAvatar(tracking.workerName),
          ),
          const SizedBox(width: 12),

          // Worker Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tracking.workerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  categoryText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFF59E0B), size: 15),
                    const SizedBox(width: 3),
                    Text(
                      tracking.workerRating,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Chat Button
          InkWell(
            onTap: onChat,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                size: 19,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackAvatar(String name) {
    final clean = name.trim();
    final initial = clean.isNotEmpty ? clean[0].toUpperCase() : 'W';
    return Container(
      width: 50,
      height: 50,
      color: const Color(0xFFE2E8F0),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }
}

/// Journey to Job / Stepper Card
class TrackingJourneyCard extends ConsumerWidget {
  final int currentStep;
  final String? category;
  final String? urduCategory;

  const TrackingJourneyCard({
    super.key,
    required this.currentStep,
    this.category,
    this.urduCategory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final resolvedCat = (category != null && category!.trim().isNotEmpty)
        ? category!.trim()
        : 'Worker';
    final resolvedUrduCat =
        (urduCategory != null && urduCategory!.trim().isNotEmpty)
            ? urduCategory!.trim()
            : (category != null && category!.trim().isNotEmpty
                ? category!.trim()
                : 'کاریگر');

    final steps = [
      isUrdu ? 'درخواست بھیجی گئی' : 'Request Sent',
      isUrdu ? '$resolvedUrduCat مل گیا' : '$resolvedCat Assigned',
      isUrdu ? 'راستے میں ہیں' : 'On the Way',
      isUrdu ? 'پہنچ گئے' : 'Arrived',
      isUrdu ? 'کام شروع ہو گیا' : 'Work Started',
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isUrdu ? strings.journeyToJob : 'On the Way to Job',
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < steps.length; i++)
            _buildStepRow(
              context: context,
              stepIndex: i,
              currentStep: currentStep,
              label: steps[i],
              isLast: i == steps.length - 1,
            ),
        ],
      ),
    );
  }

  Widget _buildStepRow({
    required BuildContext context,
    required int stepIndex,
    required int currentStep,
    required String label,
    required bool isLast,
  }) {
    final isCompleted = stepIndex < currentStep;
    final isCurrent = stepIndex == currentStep;

    Widget iconWidget;
    Color textColor;
    FontWeight fontWeight = FontWeight.normal;

    if (isCompleted) {
      iconWidget = Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Color(0xFF16A34A),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
      textColor = const Color(0xFF1E293B);
      fontWeight = FontWeight.w500;
    } else if (isCurrent) {
      iconWidget = Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFEA580C), width: 2.2),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(
            color: Color(0xFFEA580C),
            shape: BoxShape.circle,
          ),
        ),
      );
      textColor = const Color(0xFFEA580C);
      fontWeight = FontWeight.w600;
    } else {
      iconWidget = Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Color(0xFFE2E8F0),
          shape: BoxShape.circle,
        ),
      );
      textColor = const Color(0xFF94A3B8);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.5),
      child: Row(
        children: [
          iconWidget,
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: fontWeight,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Action Buttons Row (Maddat & Cancel Booking)
class TrackingActionButtons extends ConsumerWidget {
  final VoidCallback onHelp;
  final VoidCallback onCancel;

  const TrackingActionButtons({
    super.key,
    required this.onHelp,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return Row(
      children: [
        // Maddat Button (Soft Red)
        Expanded(
          child: SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onHelp,
              icon: const Icon(
                Icons.error_outline,
                size: 18,
                color: Color(0xFFDC2626),
              ),
              label: Text(
                isUrdu ? strings.maddatHelp : 'Maddat',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFDC2626),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFEE2E2),
                foregroundColor: const Color(0xFFDC2626),
                elevation: 0,
                side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Cancel Booking Button (Clean White/Navy)
        Expanded(
          child: SizedBox(
            height: 46,
            child: OutlinedButton(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isUrdu ? strings.cancelBookingAction : 'Cancel Booking',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
