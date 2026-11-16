import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sahulatgher/Providers/worker provider/home_nav/worker bottom nav provider/Dashbord_provider.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/view/widgets/worker_widgets/Dashbord_widget/Avalibility_secreen.dart';

class WorkerAvailabilityScheduleScreen extends ConsumerWidget {
  const WorkerAvailabilityScheduleScreen({super.key});

  static const List<String> _firstRowDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availability = ref.watch(workerAvailabilityProvider);
    final notifier = ref.read(workerAvailabilityProvider.notifier);

    final maxWidth = Responsive.contentMaxWidth(context);
    final horizontalPadding = Responsive.horizontalPadding(context);

    final sundayWidth = (maxWidth - (horizontalPadding * 2) - 30) / 6;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            WorkerAvailabilityHeader(onBack: () => Navigator.maybePop(context)),

            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 16,
                    ),
                    children: [
                      // Online / Offline
                      WorkerAvailabilityToggle(
                        title: 'Online / Available',
                        subtitle: availability.isOnline
                            ? 'You are available to receive new job alerts'
                            : 'You are currently offline',
                        value: availability.isOnline,
                        isOnline: true,
                        onChanged: notifier.toggleOnline,
                      ),

                      const SizedBox(height: 20),

                      // Working Days
                      const WorkerAvailabilitySectionTitle(
                        title: 'Working Days',
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: _firstRowDays.map((day) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: WorkerAvailabilityDayChip(
                                day: day,
                                isSelected: availability.selectedDays.contains(
                                  day,
                                ),
                                onTap: () => notifier.toggleDay(day),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 8),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: sundayWidth,
                          child: WorkerAvailabilityDayChip(
                            day: 'Sun',
                            isSelected: availability.selectedDays.contains(
                              'Sun',
                            ),
                            onTap: () => notifier.toggleDay('Sun'),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Working Hours
                      Row(
                        children: [
                          Expanded(
                            child: WorkerAvailabilityTimeBox(
                              label: 'Start Time',
                              time: availability.startTime,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: WorkerAvailabilityTimeBox(
                              label: 'End Time',
                              time: availability.endTime,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Service Radius
                      WorkerAvailabilityRadiusSlider(
                        radius: availability.radius,
                        onChanged: notifier.updateRadius,
                      ),

                      const SizedBox(height: 16),

                      // Emergency Jobs
                      WorkerAvailabilityToggle(
                        title: 'Emergency Jobs',
                        subtitle: 'Receive urgent job requests in your area',
                        value: availability.isEmergencyJobs,
                        onChanged: notifier.toggleEmergencyJobs,
                      ),

                      const SizedBox(height: 28),

                      // Save Changes
                      WorkerAvailabilitySaveButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Schedule changes saved successfully!',
                              ),
                              backgroundColor: AppColors.green,
                            ),
                          );

                          Navigator.maybePop(context);
                        },
                      ),

                      const SizedBox(height: 16),
                    ],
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
