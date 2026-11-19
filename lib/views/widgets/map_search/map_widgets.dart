import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/map_search/map_worker_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

/// Highly authentic Google Maps styled canvas painter
class GoogleMapsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Urban base land color (soft warm Google Maps ground)
    final baseLand = Paint()..color = const Color(0xFFE8ECE5);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), baseLand);

    // 2. Large Park / Greenery zone (Top and Top-Left)
    final parkPaint = Paint()
      ..color = const Color(0xFFBCE3BE)
      ..style = PaintingStyle.fill;

    final parkTop = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.55, 0)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.25, size.width * 0.25, size.height * 0.22)
      ..quadraticBezierTo(size.width * 0.05, size.height * 0.2, 0, size.height * 0.35)
      ..close();
    canvas.drawPath(parkTop, parkPaint);

    // Park Top-Right
    final parkRight = Path()
      ..moveTo(size.width * 0.72, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.38)
      ..quadraticBezierTo(size.width * 0.85, size.height * 0.3, size.width * 0.72, 0)
      ..close();
    canvas.drawPath(parkRight, parkPaint);

    // Park Bottom-Left
    final parkBottom = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(size.width * 0.28, size.height * 0.70, size.width * 0.32, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(parkBottom, parkPaint);

    // 3. Water body (Canal / Blue lake)
    final waterPaint = Paint()
      ..color = const Color(0xFFA5D4E8)
      ..style = PaintingStyle.fill;

    final lakePath = Path()
      ..moveTo(size.width * 0.65, size.height * 0.65)
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.58, size.width * 0.86, size.height * 0.70)
      ..quadraticBezierTo(size.width * 0.88, size.height * 0.84, size.width * 0.72, size.height * 0.82)
      ..close();
    canvas.drawPath(lakePath, waterPaint);

    // 4. Urban Blocks / Lots
    final lotPaint = Paint()
      ..color = const Color(0xFFDFE3DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (double y = 30; y < size.height; y += 42) {
      for (double x = 20; x < size.width; x += 55) {
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 42, 28),
          const Radius.circular(3),
        );
        canvas.drawRRect(r, lotPaint);
      }
    }

    // 5. Minor Residential Streets (White lines)
    final minorRoad = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    // Diagonal grid streets
    for (double offset = -size.height; offset < size.width + size.height; offset += 65) {
      canvas.drawLine(
        Offset(offset, 0),
        Offset(offset + size.height * 0.7, size.height),
        minorRoad,
      );
      canvas.drawLine(
        Offset(offset, size.height),
        Offset(offset + size.height * 0.7, 0),
        minorRoad,
      );
    }

    // 6. Secondary Avenues (wider white roads with grey casing)
    final secRoadCasing = Paint()
      ..color = const Color(0xFFD0D7D0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;

    final secRoad = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;

    // Avenue 1
    final ave1 = Path()
      ..moveTo(-10, size.height * 0.6)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.45, size.width + 10, size.height * 0.15);
    canvas.drawPath(ave1, secRoadCasing);
    canvas.drawPath(ave1, secRoad);

    // Avenue 2
    final ave2 = Path()
      ..moveTo(size.width * 0.2, -10)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.5, size.width + 10, size.height * 0.65);
    canvas.drawPath(ave2, secRoadCasing);
    canvas.drawPath(ave2, secRoad);

    // 7. Major Arterial Highway (Google Maps signature gold/orange)
    final highwayCasing = Paint()
      ..color = const Color(0xFFF3C06B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.5;

    final highway = Paint()
      ..color = const Color(0xFFFFD574)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;

    final mainHighway = Path()
      ..moveTo(-10, size.height * 0.38)
      ..lineTo(size.width * 0.48, size.height * 0.48)
      ..lineTo(size.width + 10, size.height * 0.42);
    canvas.drawPath(mainHighway, highwayCasing);
    canvas.drawPath(mainHighway, highway);

    final verticalHighway = Path()
      ..moveTo(size.width * 0.48, -10)
      ..lineTo(size.width * 0.48, size.height + 10);
    canvas.drawPath(verticalHighway, highwayCasing);
    canvas.drawPath(verticalHighway, highway);

    // 8. Subtle Map Neighborhood Labels (Typography)
    _drawText(canvas, 'DHA Phase 5', Offset(size.width * 0.18, size.height * 0.15), 11.5, const Color(0xFF8A9A86));
    _drawText(canvas, 'Main Boulevard', Offset(size.width * 0.52, size.height * 0.44), 10.0, const Color(0xFFA5926B));
    _drawText(canvas, 'Gulberg III', Offset(size.width * 0.62, size.height * 0.20), 11.0, const Color(0xFF8A9A86));
    _drawText(canvas, 'Sector B', Offset(size.width * 0.15, size.height * 0.72), 10.5, const Color(0xFF8A9A86));
    _drawText(canvas, 'Lahore Cantt', Offset(size.width * 0.68, size.height * 0.52), 10.5, const Color(0xFF8A9A86));
  }

  void _drawText(Canvas canvas, String text, Offset offset, double fontSize, Color color) {
    final textSpan = TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Floating marker pill for a worker on the map
class MapWorkerMarker extends StatelessWidget {
  final MapWorkerModel worker;
  final bool isSelected;
  final VoidCallback onTap;

  const MapWorkerMarker({
    super.key,
    required this.worker,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Dark capsule with name and distance
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.green : const Color(0xFF2C4356),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              '${worker.name} (${worker.distanceKm}km)',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 3),
          // Circle avatar with initials
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF1E2D3B),
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.green : Colors.white,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: Text(
                worker.initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Center User Location Pin (Orange Teardrop Pin)
class CenterLocationPin extends StatelessWidget {
  const CenterLocationPin({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFEF7D24),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.circle, color: Colors.white, size: 10),
          ),
        ),
        Container(
          width: 14,
          height: 5,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }
}

/// Worker Card inside the bottom sheet
class NearbyWorkerCard extends ConsumerWidget {
  final MapWorkerModel worker;
  final bool isSelected;
  final VoidCallback onBook;
  final VoidCallback onTap;

  const NearbyWorkerCard({
    super.key,
    required this.worker,
    this.isSelected = false,
    required this.onBook,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.green : const Color(0xFFE5E7EB),
            width: isSelected ? 1.6 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Dark circular avatar with initials
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFF1E2D3B),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  worker.initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Middle Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          worker.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      if (worker.hasCnicVerified) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            strings.cnicVerifiedBadge,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF15803D),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Profession and distance
                  Text(
                    '${worker.localizedProfession(isUrdu)} · ${worker.formattedDistance(isUrdu)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Rating & Price
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Color(0xFFF59E0B),
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${worker.rating} (${worker.reviewsCount} ${strings.reviews}) · ',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Rs ${worker.pricePerVisit}${strings.perVisit}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFEA580C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Book Button
            SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: onBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  strings.book,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
