class WorkerDashboardModel {
  final String greeting;
  final String workerName;
  final String totalEarnings;
  final String completedJobs;
  final String rating;

  const WorkerDashboardModel({
    required this.greeting,
    required this.workerName,
    required this.totalEarnings,
    required this.completedJobs,
    required this.rating,
  });
}

class WorkerDashboardJob {
  final String id;
  final String title;
  final String location;
  final String estimatedBudget;
  final String timeFrame;
  final String description;
  final String postedTime;
  final bool isUrgent;
  final String category;
  final String status;
  final String source; // client | business
  final String? businessName;
  final bool businessVerified;
  final int workersNeeded;
  final int filledCount;
  final double? distanceKm;

  const WorkerDashboardJob({
    required this.id,
    required this.title,
    required this.location,
    required this.estimatedBudget,
    required this.timeFrame,
    required this.description,
    required this.postedTime,
    this.isUrgent = false,
    this.category = 'ELECTRICIAN',
    this.status = 'Open',
    this.source = 'client',
    this.businessName,
    this.businessVerified = false,
    this.workersNeeded = 1,
    this.filledCount = 0,
    this.distanceKm,
  });
}
