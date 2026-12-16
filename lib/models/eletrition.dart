import 'package:sahulatgher/models/firebase/worker_model.dart';

class ElectricianModel {
  final String? workerId;
  final String name;
  final String initial;
  final String rating;
  final String jobs;
  final String distance;
  final String price;
  final String status;
  final String category;
  final bool cnicVerified;
  final bool policeVerified;
  final String? photoUrl;
  final String? phone;

  const ElectricianModel({
    this.workerId,
    required this.name,
    required this.initial,
    required this.rating,
    required this.jobs,
    required this.distance,
    required this.price,
    required this.status,
    this.category = 'Worker',
    this.cnicVerified = false,
    this.policeVerified = false,
    this.photoUrl,
    this.phone,
  });

  factory ElectricianModel.fromWorkerModel(
    WorkerModel w, {
    String? categoryOverride,
  }) {
    final trimmed = w.fullName.trim();
    final parts =
        trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final init = parts.isEmpty
        ? 'W'
        : (parts.length >= 2
            ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
            : parts[0]
                .substring(0, parts[0].length >= 2 ? 2 : 1)
                .toUpperCase());
    final rate = w.visitFee > 0
        ? w.visitFee.toInt()
        : (w.dailyRate > 0
            ? w.dailyRate.toInt()
            : ((w.monthlyRate ?? 0) > 0 ? w.monthlyRate!.toInt() : 0));
    final cnicVer = (w.badges?['cnicVerified'] as bool?) ?? w.isVerified;
    final polVer = (w.badges?['policeVerified'] as bool?) ?? w.isVerified;

    return ElectricianModel(
      workerId: w.uid,
      name: trimmed.isNotEmpty ? trimmed : 'Worker',
      initial: init,
      rating: w.rating > 0 ? w.rating.toStringAsFixed(1) : '0.0',
      jobs: '${w.jobsCompleted}',
      distance: w.city.isNotEmpty ? w.city : '',
      price: '$rate',
      status: w.isAvailable ? 'Available now' : 'Offline',
      category: categoryOverride ??
          (w.primaryCategoryId.isNotEmpty ? w.primaryCategoryId : w.profession),
      cnicVerified: cnicVer,
      policeVerified: polVer,
      photoUrl: w.photoUrl,
      phone: w.phone.isNotEmpty ? w.phone : null,
    );
  }
}
