class ElectricianModel {
  final String name;
  final String initial;
  final String rating;
  final String jobs;
  final String distance;
  final String price;
  final String status;
  final String category;

  const ElectricianModel({
    required this.name,
    required this.initial,
    required this.rating,
    required this.jobs,
    required this.distance,
    required this.price,
    required this.status,
    this.category = 'Electrician',
  });
}

final List<ElectricianModel> electricians = [
  const ElectricianModel(
    name: 'Muhammad Asif',
    initial: 'MA',
    rating: '4.8',
    jobs: '340',
    distance: '1.2',
    price: '800',
    status: 'Available now',
    category: 'Electrician',
  ),
  const ElectricianModel(
    name: 'Ahmed Khan',
    initial: 'AK',
    rating: '4.8',
    jobs: '216',
    distance: '1.2',
    price: '600',
    status: 'Available now',
    category: 'Electrician',
  ),
  const ElectricianModel(
    name: 'Imran Sheikh',
    initial: 'IS',
    rating: '4.6',
    jobs: '210',
    distance: '2.5',
    price: '700',
    status: 'Available now',
    category: 'Electrician',
  ),
  const ElectricianModel(
    name: 'Zafar Iqbal',
    initial: 'ZI',
    rating: '4.9',
    jobs: '512',
    distance: '3.1',
    price: '950',
    status: 'Available tomorrow',
    category: 'Electrician',
  ),
  const ElectricianModel(
    name: 'Naveed Khan',
    initial: 'NK',
    rating: '4.3',
    jobs: '88',
    distance: '4.0',
    price: '650',
    status: 'Available now',
    category: 'Electrician',
  ),
];

final List<ElectricianModel> plumbers = [
  const ElectricianModel(
    name: 'Rashid Ali',
    initial: 'RA',
    rating: '4.5',
    jobs: '98',
    distance: '2.1',
    price: '400',
    status: 'Available now',
    category: 'Plumber',
  ),
  const ElectricianModel(
    name: 'Kamran Akmal',
    initial: 'KA',
    rating: '4.7',
    jobs: '180',
    distance: '1.8',
    price: '500',
    status: 'Available now',
    category: 'Plumber',
  ),
  const ElectricianModel(
    name: 'Saqib Javed',
    initial: 'SJ',
    rating: '4.9',
    jobs: '290',
    distance: '3.4',
    price: '650',
    status: 'Available tomorrow',
    category: 'Plumber',
  ),
];

final List<ElectricianModel> carpenters = [
  const ElectricianModel(
    name: 'Tariq Mehmood',
    initial: 'TM',
    rating: '4.7',
    jobs: '142',
    distance: '1.6',
    price: '700',
    status: 'Available now',
    category: 'Carpenter',
  ),
  const ElectricianModel(
    name: 'Sajid Hussain',
    initial: 'SH',
    rating: '4.6',
    jobs: '115',
    distance: '2.8',
    price: '600',
    status: 'Available now',
    category: 'Carpenter',
  ),
];

final List<ElectricianModel> maids = [
  const ElectricianModel(
    name: 'Fatima Bibi',
    initial: 'FB',
    rating: '4.9',
    jobs: '340',
    distance: '0.8',
    price: '500',
    status: 'Available now',
    category: 'Maid',
  ),
  const ElectricianModel(
    name: 'Nasreen Akhtar',
    initial: 'NA',
    rating: '4.8',
    jobs: '220',
    distance: '1.4',
    price: '450',
    status: 'Available now',
    category: 'Maid',
  ),
];

List<ElectricianModel> getWorkersForCategory(String? category) {
  if (category == null || category.isEmpty) {
    return electricians;
  }
  final lower = category.toLowerCase();
  if (lower.contains('plumb')) return plumbers;
  if (lower.contains('carpent')) return carpenters;
  if (lower.contains('maid') || lower.contains('clean')) return maids;
  return electricians;
}
