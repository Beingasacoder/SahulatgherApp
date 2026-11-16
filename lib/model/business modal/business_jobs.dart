class JobPositionModel {
  final String id;
  final String title;
  final String category;
  final int workersNeeded;
  final String location;
  final String salary;

  const JobPositionModel({
    required this.id,
    this.title = '',
    this.category = '',
    this.workersNeeded = 1,
    this.location = '',
    this.salary = '',
  });

  JobPositionModel copyWith({
    String? title,
    String? category,
    int? workersNeeded,
    String? location,
    String? salary,
  }) {
    return JobPositionModel(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      workersNeeded: workersNeeded ?? this.workersNeeded,
      location: location ?? this.location,
      salary: salary ?? this.salary,
    );
  }
}
