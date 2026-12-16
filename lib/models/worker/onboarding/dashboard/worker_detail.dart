class WorkerJobDetailsModel {
  final String id;
  final String title;
  final String? urduTitle;
  final String postedTime;
  final String? urduPostedTime;
  final String clientName;
  final String location;
  final String? urduLocation;
  final String budget;
  final String? urduBudget;
  final String timeFrame;
  final String? urduTimeFrame;
  final String description;
  final String? urduDescription;
  final bool isUrgent;
  final List<String> skills;
  final List<String>? urduSkills;
  final List<String> photos;

  const WorkerJobDetailsModel({
    required this.id,
    required this.title,
    this.urduTitle,
    required this.postedTime,
    this.urduPostedTime,
    required this.clientName,
    required this.location,
    this.urduLocation,
    required this.budget,
    this.urduBudget,
    required this.timeFrame,
    this.urduTimeFrame,
    required this.description,
    this.urduDescription,
    required this.isUrgent,
    required this.skills,
    this.urduSkills,
    this.photos = const [],
  });

  String localizedTitle(bool isUrdu) =>
      isUrdu && urduTitle != null ? urduTitle! : title;

  String localizedPostedTime(bool isUrdu) =>
      isUrdu && urduPostedTime != null ? urduPostedTime! : postedTime;

  String localizedLocation(bool isUrdu) =>
      isUrdu && urduLocation != null ? urduLocation! : location;

  String localizedBudget(bool isUrdu) =>
      isUrdu && urduBudget != null ? urduBudget! : budget;

  String localizedTimeFrame(bool isUrdu) =>
      isUrdu && urduTimeFrame != null ? urduTimeFrame! : timeFrame;

  String localizedDescription(bool isUrdu) =>
      isUrdu && urduDescription != null ? urduDescription! : description;

  List<String> localizedSkills(bool isUrdu) =>
      isUrdu && urduSkills != null ? urduSkills! : skills;
}
