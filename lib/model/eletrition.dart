
class ElectricianModel {
  final String name;
  final String initial;
  final String rating;
  final String jobs;
  final String distance;
  final String price;
  final String status;

  const ElectricianModel({
    required this.name,
    required this.initial,
    required this.rating,
    required this.jobs,
    required this.distance,
    required this.price,
    required this.status,
  });
}

final List<ElectricianModel> electricians = [
  ElectricianModel(
    name: 'Muhammad Asif',
    initial: 'MA',
    rating: '4.8',
    jobs: '340',
    distance: '1.2',
    price: '800',
    status: 'Available now',
  ),
  ElectricianModel(
    name: 'Imran Sheikh',
    initial: 'IS',
    rating: '4.6',
    jobs: '210',
    distance: '2.5',
    price: '700',
    status: 'Available now',
  ),
  ElectricianModel(
    name: 'Zafar Iqbal',
    initial: 'ZI',
    rating: '4.9',
    jobs: '512',
    distance: '3.1',
    price: '950',
    status: 'Available tomorrow',
  ),
  ElectricianModel(
    name: 'Naveed Khan',
    initial: 'NK',
    rating: '4.3',
    jobs: '88',
    distance: '4.0',
    price: '650',
    status: 'Available now',
  ),
];
