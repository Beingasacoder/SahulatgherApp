import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/models/map_search/map_worker_model.dart';
import 'package:sahulatgher/theme/app_color.dart';

/// Custom Painter that renders an elegant, realistic vector city map
class CityMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Base map background (soft urban beige/grey)
    final bgPaint = Paint()..color = const Color(0xFFF1EDE6);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Green park zones
    final parkPaint = Paint()
      ..color = const Color(0xFFD4E7CE)
      ..style = PaintingStyle.fill;

    // Top-left park
    final pathPark1 = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.45, 0)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.22, 0, size.height * 0.28)
      ..close();
    canvas.drawPath(pathPark1, parkPaint);

    // Top-right park
    final pathPark2 = Path()
      ..moveTo(size.width * 0.72, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.35)
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.25, size.width * 0.72, 0)
      ..close();
    canvas.drawPath(pathPark2, parkPaint);

    // Bottom-left park
    final pathPark3 = Path()
      ..moveTo(0, size.height * 0.6)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.65, size.width * 0.35, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(pathPark3, parkPaint);

    // 3. Lake / river water bodies (soft cyan/blue)
    final waterPaint = Paint()
      ..color = const Color(0xFFC3DEEE)
      ..style = PaintingStyle.fill;

    final lakePath = Path()
      ..moveTo(size.width * 0.65, size.height * 0.62)
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.55, size.width * 0.82, size.height * 0.68)
      ..quadraticBezierTo(size.width * 0.84, size.height * 0.78, size.width * 0.70, size.height * 0.76)
      ..close();
    canvas.drawPath(lakePath, waterPaint);

    // 4. City block layout / grid borders
    final blockBorder = Paint()
      ..color = const Color(0xFFE2DDD2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (double y = 40; y < size.height; y += 45) {
      for (double x = 30; x < size.width; x += 60) {
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 45, 32),
          const Radius.circular(4),
        );
        canvas.drawRRect(r, blockBorder);
      }
    }

    // 5. Secondary roads (white with subtle outline)
    final secondaryRoadCasing = Paint()
      ..color = const Color(0xFFDED8CD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0;

    final secondaryRoad = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0;

    // Road 1 (Diagonal bottom-left to top-right)
    final road1 = Path()
      ..moveTo(-20, size.height * 0.7)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.45, size.width + 20, size.height * 0.15);
    canvas.drawPath(road1, secondaryRoadCasing);
    canvas.drawPath(road1, secondaryRoad);

    // Road 2 (Top-left to center-right)
    final road2 = Path()
      ..moveTo(size.width * 0.15, -20)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.5, size.width + 20, size.height * 0.6);
    canvas.drawPath(road2, secondaryRoadCasing);
    canvas.drawPath(road2, secondaryRoad);

    // 6. Major Highway / Primary road (orange/gold accent)
    final mainRoadCasing = Paint()
      ..color = const Color(0xFFEFBB6F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0;

    final mainRoad = Paint()
      ..color = const Color(0xFFFFD580)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5;

    final highway = Path()
      ..moveTo(-20, size.height * 0.35)
      ..lineTo(size.width * 0.48, size.height * 0.48)
      ..lineTo(size.width + 20, size.height * 0.42);

    canvas.drawPath(highway, mainRoadCasing);
    canvas.drawPath(highway, mainRoad);

    // Vertical arterial road
    final verticalRoad = Path()
      ..moveTo(size.width * 0.5, -20)
      ..lineTo(size.width * 0.48, size.height + 20);
    canvas.drawPath(verticalRoad, mainRoadCasing);
    canvas.drawPath(verticalRoad, mainRoad);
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
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
          width: 36,
          height: 36,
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
        // Ground shadow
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
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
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
