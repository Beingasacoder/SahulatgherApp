class ProfileSetupModel {
  final String name;
  final String? email;
  final String phone;
  final String city;

  const ProfileSetupModel({
    required this.name,
    this.email,
    required this.phone,
    required this.city,
  });
}

const List<String> profileCities = [
  'Lahore',
  'Karachi',
  'Islamabad',
  'Bahawalpur',
];
