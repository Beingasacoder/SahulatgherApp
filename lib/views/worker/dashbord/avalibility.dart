import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/dashbord_provider.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/availability_screen.dart';

class WorkerAvailabilityScheduleScreen extends ConsumerStatefulWidget {
  const WorkerAvailabilityScheduleScreen({super.key});

  @override
  ConsumerState<WorkerAvailabilityScheduleScreen> createState() =>
      _WorkerAvailabilityScheduleScreenState();
}

class _WorkerAvailabilityScheduleScreenState
    extends ConsumerState<WorkerAvailabilityScheduleScreen> {
  static const List<String> _firstRowDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  bool _initialized = false;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final worker = ref.read(currentWorkerProfileProvider).value;
      if (worker?.availability != null) {
        ref
            .read(workerAvailabilityProvider.notifier)
            .setFromMap(worker!.availability!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                        onPressed: _isSaving
                            ? () {}
                            : () async {
                                setState(() => _isSaving = true);
                                try {
                                  final user = ref.read(firebaseUserProvider).value ??
                                      ref.read(authServiceProvider).currentUser;
                                  if (user != null) {
                                    await ref
                                        .read(workerServiceProvider)
                                        .saveAvailabilitySchedule(
                                          uid: user.uid,
                                          isOnline: availability.isOnline,
                                          days: availability.selectedDays.toList(),
                                          startTime: availability.startTime,
                                          endTime: availability.endTime,
                                          serviceRadiusKm: availability.radius,
                                          emergencyJobs:
                                              availability.isEmergencyJobs,
                                        );
                                  }

                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Schedule changes saved successfully!',
                                      ),
                                      backgroundColor: AppColors.green,
                                    ),
                                  );

                                  Navigator.maybePop(context);
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error saving schedule: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isSaving = false);
                                  }
                                }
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
