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

// Electricians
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

// Plumbers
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
  const ElectricianModel(
    name: 'Farhan Tariq',
    initial: 'FT',
    rating: '4.6',
    jobs: '115',
    distance: '1.5',
    price: '450',
    status: 'Available now',
    category: 'Plumber',
  ),
];

// Carpenters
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
  const ElectricianModel(
    name: 'Babar Carpenter',
    initial: 'BC',
    rating: '4.8',
    jobs: '230',
    distance: '3.2',
    price: '850',
    status: 'Available now',
    category: 'Carpenter',
  ),
];

// Painters
final List<ElectricianModel> painters = [
  const ElectricianModel(
    name: 'Zubair Painter',
    initial: 'ZP',
    rating: '4.8',
    jobs: '175',
    distance: '1.9',
    price: '650',
    status: 'Available now',
    category: 'Painter',
  ),
  const ElectricianModel(
    name: 'Waqas Rang Saz',
    initial: 'WR',
    rating: '4.6',
    jobs: '120',
    distance: '2.4',
    price: '600',
    status: 'Available now',
    category: 'Painter',
  ),
  const ElectricianModel(
    name: 'Asif Painter',
    initial: 'AP',
    rating: '4.9',
    jobs: '310',
    distance: '1.1',
    price: '750',
    status: 'Available tomorrow',
    category: 'Painter',
  ),
];

// Maids / Cleaners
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
  const ElectricianModel(
    name: 'Shazia Parveen',
    initial: 'SP',
    rating: '4.7',
    jobs: '190',
    distance: '2.0',
    price: '400',
    status: 'Available now',
    category: 'Maid',
  ),
];

// AC Technicians
final List<ElectricianModel> acTechnicians = [
  const ElectricianModel(
    name: 'Shahid AC Tech',
    initial: 'ST',
    rating: '4.9',
    jobs: '420',
    distance: '1.5',
    price: '900',
    status: 'Available now',
    category: 'AC Repair',
  ),
  const ElectricianModel(
    name: 'Usman Cool Service',
    initial: 'UC',
    rating: '4.7',
    jobs: '185',
    distance: '2.6',
    price: '800',
    status: 'Available now',
    category: 'AC Repair',
  ),
];

// Drivers
final List<ElectricianModel> drivers = [
  const ElectricianModel(
    name: 'Ghulam Abbas',
    initial: 'GA',
    rating: '4.8',
    jobs: '160',
    distance: '1.3',
    price: '550',
    status: 'Available now',
    category: 'Driver',
  ),
  const ElectricianModel(
    name: 'Rafiq Driver',
    initial: 'RD',
    rating: '4.6',
    jobs: '95',
    distance: '2.9',
    price: '500',
    status: 'Available now',
    category: 'Driver',
  ),
];

// Cooks
final List<ElectricianModel> cooks = [
  const ElectricianModel(
    name: 'Chef Naveed',
    initial: 'CN',
    rating: '4.9',
    jobs: '280',
    distance: '1.7',
    price: '750',
    status: 'Available now',
    category: 'Cook',
  ),
  const ElectricianModel(
    name: 'Bashir Bawarchi',
    initial: 'BB',
    rating: '4.7',
    jobs: '210',
    distance: '2.2',
    price: '650',
    status: 'Available now',
    category: 'Cook',
  ),
];

List<ElectricianModel> getWorkersForCategory(String? category) {
  if (category == null || category.isEmpty) {
    return electricians;
  }
  final lower = category.toLowerCase().trim();
  if (lower.contains('plumb')) return plumbers;
  if (lower.contains('carpent') || lower.contains('barhai')) return carpenters;
  if (lower.contains('paint') || lower.contains('rang')) return painters;
  if (lower.contains('maid') || lower.contains('kaam wali') || lower.contains('clean')) return maids;
  if (lower.contains('ac') || lower.contains('refriger')) return acTechnicians;
  if (lower.contains('driver')) return drivers;
  if (lower.contains('cook') || lower.contains('bawarchi') || lower.contains('chef')) return cooks;
  return electricians;
}
