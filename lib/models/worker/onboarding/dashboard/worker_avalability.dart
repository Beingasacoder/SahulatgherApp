class WorkerAvailabilityModel {
  final bool isOnline;
  final bool isEmergencyJobs;
  final double radius;
  final String startTime;
  final String endTime;
  final Set<String> selectedDays;

  const WorkerAvailabilityModel({
    required this.isOnline,
    required this.isEmergencyJobs,
    required this.radius,
    required this.startTime,
    required this.endTime,
    required this.selectedDays,
  });

  WorkerAvailabilityModel copyWith({
    bool? isOnline,
    bool? isEmergencyJobs,
    double? radius,
    String? startTime,
    String? endTime,
    Set<String>? selectedDays,
  }) {
    return WorkerAvailabilityModel(
      isOnline: isOnline ?? this.isOnline,
      isEmergencyJobs: isEmergencyJobs ?? this.isEmergencyJobs,
      radius: radius ?? this.radius,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      selectedDays: selectedDays ?? this.selectedDays,
    );
  }
}