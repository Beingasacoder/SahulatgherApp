class WorkerProfileModel {
  final String name;
  final String experience;
  final String about;
  final String workArea;

  const WorkerProfileModel({
    required this.name,
    required this.experience,
    required this.about,
    required this.workArea, 
  });

  WorkerProfileModel copyWith({
    String? name,
    String? experience,
    String? about,
    String? workArea,
  }) {
    return WorkerProfileModel(
      name: name ?? this.name,
      experience: experience ?? this.experience,
      about: about ?? this.about,
      workArea: workArea ?? this.workArea,
    );
  }

  factory WorkerProfileModel.initial() {
    return const WorkerProfileModel(
      name: 'Ahmed Khan',
      experience: '5+ years of experience',
      about:
          'I have 5 years of experience in domestic and commercial wiring, DB fitting, and short-circuit troubleshooting.',
      workArea: 'Lahore (DHA, Gulberg, Model Town)',
    );
  }


}
