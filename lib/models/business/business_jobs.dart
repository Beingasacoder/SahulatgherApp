class JobPositionModel {
  final String id;
  final String title;
  final String category;
  final String categoryId;
  final String workerType; // skilled | unskilled
  final int workersNeeded;
  final String location;
  final String salary;
  final String description;

  const JobPositionModel({
    required this.id,
    this.title = '',
    this.category = '',
    this.categoryId = '',
    this.workerType = 'skilled',
    this.workersNeeded = 1,
    this.location = '',
    this.salary = '',
    this.description = '',
  });

  JobPositionModel copyWith({
    String? title,
    String? category,
    String? categoryId,
    String? workerType,
    int? workersNeeded,
    String? location,
    String? salary,
    String? description,
  }) {
    return JobPositionModel(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      workerType: workerType ?? this.workerType,
      workersNeeded: workersNeeded ?? this.workersNeeded,
      location: location ?? this.location,
      salary: salary ?? this.salary,
      description: description ?? this.description,
    );
  }
}
