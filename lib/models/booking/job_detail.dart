class JobDetailsModel {
  final String status;
  final String postedTime;
  final String title;
  final String description;
  final String budget;
  final String location;
  final List<JobBidModel> bids;
  final List<String> photos;

  const JobDetailsModel({
    required this.status,
    required this.postedTime,
    required this.title,
    required this.description,
    required this.budget,
    required this.location,
    required this.bids,
    this.photos = const [],
  });
}

class JobBidModel {
  final String name;
  final String rating;
  final String jobs;
  final String price;
  final String time;
  final String? photoUrl;

  const JobBidModel({
    required this.name,
    required this.rating,
    required this.jobs,
    required this.price,
    required this.time,
    this.photoUrl,
  });
}
