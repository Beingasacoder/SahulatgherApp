
class AllBidModel {
  final String name;
  final String initial;
  final String rating;
  final String jobs;
  final String amount;
  final String time;
  final String description;
  final String status;
  final String? photoUrl;
  final List<String> portfolio;

  const AllBidModel({
    required this.name,
    required this.initial,
    required this.rating,
    required this.jobs,
    required this.amount,
    required this.time,
    required this.description,
    this.status = 'New',
    this.photoUrl,
    this.portfolio = const [],
  });

  AllBidModel copyWith({
    String? status,
    String? photoUrl,
    List<String>? portfolio,
  }) {
    return AllBidModel(
      name: name,
      initial: initial,
      rating: rating,
      jobs: jobs,
      amount: amount,
      time: time,
      description: description,
      status: status ?? this.status,
      photoUrl: photoUrl ?? this.photoUrl,
      portfolio: portfolio ?? this.portfolio,
    );
  }
}
