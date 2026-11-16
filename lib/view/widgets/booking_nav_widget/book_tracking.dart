import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/model/booking_nav_model/book_tracking.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/theme/theme.dart';

enum StepState { done, current, pending }

// MAP CARD

class TrackingMapCard extends StatelessWidget {
  final LatLng worker;
  final LatLng customer;
  final double height;
  final String estimatedTime;

  const TrackingMapCard({
    super.key,
    required this.worker,
    required this.customer,
    required this.height,
    required this.estimatedTime,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: const Color(0xFFF1F3F5),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 18,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$estimatedTime to arrival',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: height,
              child: FlutterMap(
                options: MapOptions(
                  initialCameraFit: CameraFit.bounds(
                    bounds: LatLngBounds.fromPoints([worker, customer]),
                    padding: const EdgeInsets.all(40),
                  ),
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.sahulatgher',
                  ),
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [worker, customer],
                        strokeWidth: 4,
                        color: AppColors.green,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: customer,
                        width: 40,
                        height: 40,
                        alignment: Alignment.topCenter,
                        child: const Icon(
                          Icons.location_on,
                          color: AppColors.orange,
                          size: 38,
                        ),
                      ),
                      Marker(
                        point: worker,
                        width: 38,
                        height: 38,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.navigation,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const RichAttributionWidget(
                    alignment: AttributionAlignment.bottomRight,
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// WORKER CARD

class TrackingWorkerCard extends StatelessWidget {
  final BookingTrackingModel booking;

  const TrackingWorkerCard({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final avatarSize = Responsive.wp(context, 13).clamp(46.0, 64.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(
                booking.workerImage,
                width: avatarSize,
                height: avatarSize,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: avatarSize,
                  height: avatarSize,
                  color: const Color(0xFFE9EEF5),
                  child: const Icon(
                    Icons.person,
                    color: AppColors.navy,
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
                    booking.workerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    booking.workerCategory,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 16,
                        color: AppColors.orange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        booking.workerRating,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            const _RoundIconButton(icon: Icons.phone_outlined),
            const SizedBox(width: 7),
            const _RoundIconButton(icon: Icons.chat_bubble_outline),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;

  const _RoundIconButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF1F3F5),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {},
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            Icons.circle_outlined,
            size: 19,
            color: AppColors.navy,
          ),
        ),
      ),
    );
  }
}

// PROGRESS CARD

class TrackingProgressCard extends StatelessWidget {
  final int currentStep;

  const TrackingProgressCard({
    super.key,
    required this.currentStep,
  });

  StepState stateOf(int index) {
    if (index < currentStep) return StepState.done;
    if (index == currentStep) return StepState.current;
    return StepState.pending;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Progress',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            for (int i = 0; i < bookingTrackingSteps.length; i++)
              TrackingStepRow(
                label: bookingTrackingSteps[i],
                state: stateOf(i),
              ),
          ],
        ),
      ),
    );
  }
}

class TrackingStepRow extends StatelessWidget {
  final String label;
  final StepState state;

  const TrackingStepRow({
    super.key,
    required this.label,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    Widget marker;
    Color textColor;
    FontWeight weight = FontWeight.w500;

    switch (state) {
      case StepState.done:
        marker = Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: AppColors.green,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check,
            size: 14,
            color: Colors.white,
          ),
        );
        textColor = AppColors.navy;

      case StepState.current:
        marker = Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.orange,
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.orange,
              shape: BoxShape.circle,
            ),
          ),
        );
        textColor = AppColors.orange;
        weight = FontWeight.w600;

      case StepState.pending:
        marker = Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Color(0xFFEEF0F3),
            shape: BoxShape.circle,
          ),
        );
        textColor = AppColors.textGrey;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          marker,
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 14),
                fontWeight: weight,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
