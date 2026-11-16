class JobDetailsModel {
  final String status;
  final String postedTime;
  final String title;
  final String description;
  final String budget;
  final String location;
  final List<JobBidModel> bids;

  const JobDetailsModel({
    required this.status,
    required this.postedTime,
    required this.title,
    required this.description,
    required this.budget,
    required this.location,
    required this.bids,
  });
}

class JobBidModel {
  final String name;
  final String rating;
  final String jobs;
  final String price;
  final String time;

  const JobBidModel({
    required this.name,
    required this.rating,
    required this.jobs,
    required this.price,
    required this.time,
  });
}

const jobDetailsData = JobDetailsModel(
  status: 'Pending',
  postedTime: 'Posted: 2 hours ago',
  title: 'Ghar ki complete wiring',
  description:
      'Complete wiring is required for 3 rooms and the kitchen. '
      'New boards need to be installed and the short-circuit issue '
      'needs to be fixed. Work should start as soon as possible.',
  budget: 'Rs 3,000 – 4,000',
  location: 'DHA Phase 5, Lahore',
  bids: [
    JobBidModel(
      name: 'Sajid Mahmood',
      rating: '4.8',
      jobs: '124',
      price: '3,200',
      time: 'Today Evening',
    ),
    JobBidModel(
      name: 'Irfan Ali',
      rating: '4.6',
      jobs: '89',
      price: '3,000',
      time: 'Tomorrow Morning',
    ),
  ],
);
