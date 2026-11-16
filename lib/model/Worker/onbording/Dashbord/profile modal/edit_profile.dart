class WorkerProfileEditModel {
  final String name;
  final String phone;
  final String experience;
  final String city;
  final String serviceAreas;
  final String bio;

  const WorkerProfileEditModel({
    required this.name,
    required this.phone,
    required this.experience,
    required this.city,
    required this.serviceAreas,
    required this.bio,
  });

  WorkerProfileEditModel copyWith({
    String? name,
    String? phone,
    String? experience,
    String? city,
    String? serviceAreas,
    String? bio,
  }) {
    return WorkerProfileEditModel(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      experience: experience ?? this.experience,
      city: city ?? this.city,
      serviceAreas: serviceAreas ?? this.serviceAreas,
      bio: bio ?? this.bio,
    );
  }
}
