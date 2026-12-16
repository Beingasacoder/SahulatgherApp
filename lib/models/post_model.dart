
class JobPostModel {
  final String category;
  final String title;
  final String description;
  final String budget;

  const JobPostModel({
    this.category = 'Electrician',
    this.title = '',
    this.description = '',
    this.budget = '',
  });

  JobPostModel copyWith({
    String? category,
    String? title,
    String? description,
    String? budget,
  }) {
    return JobPostModel(
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      budget: budget ?? this.budget,
    );
  }
}

const List<String> jobCategories = [
  'Electrician',
  'Plumber',
  'Carpenter',
  'AC Repair',
];
