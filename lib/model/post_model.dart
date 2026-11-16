
class JobPostModel {
  final String category;
  final String title;
  final String description;

  const JobPostModel({
    this.category = 'Electrician',
    this.title = '',
    this.description = '',
  });

  JobPostModel copyWith({
    String? category,
    String? title,
    String? description,
  }) {
    return JobPostModel(
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }
}

const List<String> jobCategories = [
  'Electrician',
  'Plumber',
  'Carpenter',
  'AC Repair',
];
