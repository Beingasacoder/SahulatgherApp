enum VerificationStatus { pending, underReview, uploadRequired }

class WorkerVerificationDocument {
  final String id;
  final String title;
  final String? urduTitle;
  final String date;
  final String? urduDate;
  final VerificationStatus status;

  const WorkerVerificationDocument({
    required this.id,
    required this.title,
    this.urduTitle,
    required this.date,
    this.urduDate,
    required this.status,
  });

  WorkerVerificationDocument copyWith({
    String? title,
    String? urduTitle,
    String? date,
    String? urduDate,
    VerificationStatus? status,
  }) {
    return WorkerVerificationDocument(
      id: id,
      title: title ?? this.title,
      urduTitle: urduTitle ?? this.urduTitle,
      date: date ?? this.date,
      urduDate: urduDate ?? this.urduDate,
      status: status ?? this.status,
    );
  }
}
