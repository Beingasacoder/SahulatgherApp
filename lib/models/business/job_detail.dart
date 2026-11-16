class JobModel {
  final String title;
  final String salary;
  final String postedDate;
  final String location;
  final int requiredWorkers;
  final int filledWorkers;

  const JobModel({
    required this.title,
    required this.salary,
    required this.postedDate,
    required this.location,
    required this.requiredWorkers,
    required this.filledWorkers,
  });

  double get fillProgress =>
      requiredWorkers == 0 ? 0 : filledWorkers / requiredWorkers;
}

class ApplicantModel {
  final String id;
  final String name;
  final double rating;
  final String specialty;
  final String expectedSalary;

  const ApplicantModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.specialty,
    required this.expectedSalary,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
