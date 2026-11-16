class WorkerReviewModel {
  final String id;
  final String name;
  final String date;
  final String tag;
  final int rating;
  final String comment;
  final String initials;

  const WorkerReviewModel({
    required this.id,
    required this.name,
    required this.date,
    required this.tag,
    required this.rating,
    required this.comment,
    required this.initials,
  });
}