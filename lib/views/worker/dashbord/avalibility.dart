import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/auth/auth_viewmodel.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/dashbord_provider.dart';
import 'package:sahulatgher/viewmodels/worker/home_nav/bottom_nav/worker_dashbord.dart';
import 'package:sahulatgher/views/widgets/worker_widgets/dashboard/availability_screen.dart';

class _AvailabilitySavingNotifier extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  void setSaving(bool value) => state = value;
}

final _availabilitySavingProvider =
    NotifierProvider.autoDispose<_AvailabilitySavingNotifier, bool>(
  _AvailabilitySavingNotifier.new,
);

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final worker = ref.read(currentWorkerProfileProvider).value;
      if (worker?.availability != null) {
        ref
            .read(workerAvailabilityProvider.notifier)
            .setFromMap(worker!.availability!);
      }
    });
  }

  Future<void> _pickTime(
    BuildContext context, {
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    TimeOfDay initial = const TimeOfDay(hour: 9, minute: 0);
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$', caseSensitive: false)
        .firstMatch(current.trim());
    if (match != null) {
      var h = int.tryParse(match.group(1) ?? '') ?? 9;
      final m = int.tryParse(match.group(2) ?? '') ?? 0;
      final ampm = (match.group(3) ?? '').toUpperCase();
      if (ampm == 'PM' && h < 12) h += 12;
      if (ampm == 'AM' && h == 12) h = 0;
      initial = TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
    }
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final h12 = picked.hour % 12 == 0 ? 12 : picked.hour % 12;
    final minStr = picked.minute.toString().padLeft(2, '0');
    final period = picked.hour >= 12 ? 'PM' : 'AM';
    onSelected('${h12.toString().padLeft(2, '0')}:$minStr $period');
  }

  @override
  Widget build(BuildContext context) {
    final availability = ref.watch(workerAvailabilityProvider);
    final notifier = ref.read(workerAvailabilityProvider.notifier);
    final isOnline = ref.watch(workerOnlineProvider);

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
                      // Online / Offline — Single source of truth (workerOnlineProvider)
                      WorkerAvailabilityToggle(
                        title: 'Online / Available',
                        subtitle: isOnline
                            ? 'You are available to receive new job alerts'
                            : 'You are currently offline',
                        value: isOnline,
                        isOnline: isOnline,
                        onChanged: () {
                          ref.read(workerOnlineProvider.notifier).toggleOnline(!isOnline);
                        },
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
                              onTap: () => _pickTime(
                                context,
                                current: availability.startTime,
                                onSelected: notifier.updateStartTime,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: WorkerAvailabilityTimeBox(
                              label: 'End Time',
                              time: availability.endTime,
                              onTap: () => _pickTime(
                                context,
                                current: availability.endTime,
                                onSelected: notifier.updateEndTime,
                              ),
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
                        showUrgentBadge: true,
                        onChanged: notifier.toggleEmergencyJobs,
                      ),

                      const SizedBox(height: 28),

                      // Save Changes
                      WorkerAvailabilitySaveButton(
                        onPressed: ref.watch(_availabilitySavingProvider)
                            ? () {}
                            : () async {
                                ref
                                    .read(_availabilitySavingProvider.notifier)
                                    .setSaving(true);
                                try {
                                  final user = ref.read(firebaseUserProvider).value ??
                                      ref.read(authServiceProvider).currentUser;
                                  if (user != null) {
                                    final currentOnline = ref.read(workerOnlineProvider);
                                    await ref
                                        .read(workerServiceProvider)
                                        .saveAvailabilitySchedule(
                                          uid: user.uid,
                                          isOnline: currentOnline,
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
                                    ref
                                        .read(_availabilitySavingProvider
                                            .notifier)
                                        .setSaving(false);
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
