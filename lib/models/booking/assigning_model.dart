class WorkerAssignedModel {
  final String name;
  final String role;
  final String image;
  final String rating;
  final String completedTasks;
  final String startDate;
  final String salary;
  final String workingHours;
  final String workDays;
  final String trialEndDate;
  final String coordinatorInitials;
  final String coordinatorName;

  const WorkerAssignedModel({
    required this.name,
    required this.role,
    required this.image,
    required this.rating,
    required this.completedTasks,
    required this.startDate,
    required this.salary,
    required this.workingHours,
    this.workDays = '',
    this.trialEndDate = '',
    required this.coordinatorInitials,
    required this.coordinatorName,
  });
}

const workerAssignedData = WorkerAssignedModel(
  name: 'Fatima Bibi',
  role: 'Housemaid',
  image:
      'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=200&q=80',
  rating: '4.8/5',
  completedTasks: '12 completed tasks',
  startDate: '01 November 2024',
  salary: 'Rs 15,000 / Month',
  workingHours: '8:00 AM - 2:00 PM',
  coordinatorInitials: 'AS',
  coordinatorName: 'Ahmed (Staff Admin)',
);
