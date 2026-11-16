class WorkerSettingsModel {
  final bool isAvailable;

  const WorkerSettingsModel({this.isAvailable = true});

  WorkerSettingsModel copyWith({bool? isAvailable}) {
    return WorkerSettingsModel(isAvailable: isAvailable ?? this.isAvailable);
  }
}
