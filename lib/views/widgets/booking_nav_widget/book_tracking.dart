import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/booking/book_tracking.dart';

/// Top Map & ETA Preview Card
class TrackingEtaMapCard extends StatelessWidget {
  final String estimatedTime;

  const TrackingEtaMapCard({
    super.key,
    required this.estimatedTime,
  });

  @override
  Widget build(BuildContext context) {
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
                  : '$estimatedTime mein pohanchein ge';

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

          // Map Graphic Preview (styled route map canvas)
          SizedBox(
            height: 140,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TrackingRoutePainter(),
                  ),
                ),
                // Center Car / Worker Pin
                Center(
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.directions_car,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingRoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Soft map terrain
    final bgPaint = Paint()..color = const Color(0xFFD6E4ED);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Green patch
    final parkPaint = Paint()
      ..color = const Color(0xFFC7E2D5)
      ..style = PaintingStyle.fill;
    final parkPath = Path()
      ..moveTo(0, size.height * 0.4)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.3, size.width * 0.4, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(parkPath, parkPaint);

    // Road grid
    final roadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    for (double y = 15; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), roadPaint);
    }
    for (double x = 20; x < size.width; x += 35) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), roadPaint);
    }

    // Main Avenue
    final mainRoad = Paint()
      ..color = const Color(0xFFFFF2D1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0;

    final avenue = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(size.width * 0.5, size.height * 0.5, size.width, size.height * 0.3);
    canvas.drawPath(avenue, mainRoad);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Worker Info Card
class TrackingWorkerCard extends ConsumerWidget {
  final BookingTrackingModel tracking;
  final VoidCallback onCall;
  final VoidCallback onChat;

  const TrackingWorkerCard({
    super.key,
    required this.tracking,
    required this.onCall,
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
            child: Image.asset(
              tracking.workerImage,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 50,
                height: 50,
                color: const Color(0xFFE2E8F0),
                child: const Icon(Icons.person, color: Color(0xFF64748B), size: 28),
              ),
            ),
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

          // Call Button
          InkWell(
            onTap: onCall,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone,
                size: 19,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          const SizedBox(width: 8),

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
}

/// Journey to Job / Stepper Card
class TrackingJourneyCard extends ConsumerWidget {
  final int currentStep;

  const TrackingJourneyCard({
    super.key,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    final steps = [
      isUrdu ? 'درخواست بھیجی گئی (Request Sent)' : 'Request Bheji Gyi',
      isUrdu ? 'مستری مل گیا (Worker Assigned)' : 'Mistri Mil Gya',
      isUrdu ? 'راستے میں ہیں (On the Way)' : 'Raste mein hain (On the Way)',
      isUrdu ? 'پہنچ گئے (Arrived)' : 'Pohanchan Gye (Arrived)',
      isUrdu ? 'کام شروع ہو گیا (Work Started)' : 'Kaam Shuru Ho Gya',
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
            isUrdu ? strings.journeyToJob : 'Kaam Ki Taraf Safar',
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
