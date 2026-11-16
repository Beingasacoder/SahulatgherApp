
class AllBidModel {
  final String name;
  final String initial;
  final String rating;
  final String jobs;
  final String amount;
  final String time;
  final String description;
  final String status;

  const AllBidModel({
    required this.name,
    required this.initial,
    required this.rating,
    required this.jobs,
    required this.amount,
    required this.time,
    required this.description,
    this.status = 'New',
  });

  AllBidModel copyWith({String? status}) {
    return AllBidModel(
      name: name,
      initial: initial,
      rating: rating,
      jobs: jobs,
      amount: amount,
      time: time,
      description: description,
      status: status ?? this.status,
    );
  }
}

const List<AllBidModel> demoBids = [
  AllBidModel(
    name: 'Sajid Mahmood',
    initial: 'SM',
    rating: '4.8',
    jobs: '124',
    amount: '3,200',
    time: 'Today Evening',
    description: 'I can check and repair the wiring this evening.',
  ),
  AllBidModel(
    name: 'Irfan Ali',
    initial: 'IA',
    rating: '4.6',
    jobs: '89',
    amount: '3,000',
    time: 'Tomorrow Morning',
    description: 'I will repair the wiring and switchboards tomorrow.',
  ),
  AllBidModel(
    name: 'Faisal Khan',
    initial: 'FK',
    rating: '4.9',
    jobs: '210',
    amount: '3,500',
    time: 'Tonight',
    description: 'I will perform emergency inspection and safe wiring repair.',
  ),
  AllBidModel(
    name: 'Tahir Hussain',
    initial: 'TH',
    rating: '4.7',
    jobs: '156',
    amount: '3,100',
    time: 'Tomorrow Afternoon',
    description: 'I can handle wiring and electrical board work.',
  ),
  AllBidModel(
    name: 'Ahmed Raza',
    initial: 'AR',
    rating: '4.8',
    jobs: '180',
    amount: '3,400',
    time: 'Tomorrow Evening',
    description: 'I will provide professional wiring and safety checking.',
  ),
];
