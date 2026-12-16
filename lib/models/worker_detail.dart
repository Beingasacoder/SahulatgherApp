import 'package:sahulatgher/models/eletrition.dart';

class WorkerReviewModel {
  final String customerName;
  final String initials;
  final String rating;
  final String date;
  final String comment;
  final bool isUrdu;

  const WorkerReviewModel({
    required this.customerName,
    required this.initials,
    required this.rating,
    required this.date,
    required this.comment,
    this.isUrdu = false,
  });
}

class WorkerDetailModel {
  final String? workerId;
  final String name;
  final String initials;
  final String profession;
  final String rating;
  final String totalReviews;
  final String experience;
  final String completedJobs;
  final String price;
  final String? photoUrl;
  final List<String> verificationBadges;
  final WorkerReviewModel review;

  const WorkerDetailModel({
    this.workerId,
    required this.name,
    required this.initials,
    required this.profession,
    required this.rating,
    required this.totalReviews,
    required this.experience,
    required this.completedJobs,
    required this.price,
    this.photoUrl,
    required this.verificationBadges,
    required this.review,
  });

  factory WorkerDetailModel.fromElectrician(ElectricianModel worker) {
    final badges = <String>[
      if (worker.cnicVerified) 'CNIC Verified',
      if (worker.policeVerified) 'Police Certified',
    ];
    return WorkerDetailModel(
      workerId: worker.workerId,
      name: worker.name,
      initials: worker.initial,
      profession: worker.category,
      rating: worker.rating,
      totalReviews: worker.jobs,
      experience: '',
      completedJobs: worker.jobs,
      price: worker.price,
      photoUrl: worker.photoUrl,
      verificationBadges: badges,
      review: const WorkerReviewModel(
        customerName: 'Client',
        initials: 'CL',
        rating: '0.0',
        date: '',
        comment: '',
      ),
    );
  }
}

// My Booking model

class BusinessBooking {
  final String id;
  final String workerName;
  final String service;
  final String date;
  final String shift;
  final String price;
  final String status;
  final String initials;

  const BusinessBooking({
    required this.id,
    required this.workerName,
    required this.service,
    required this.date,
    required this.shift,
    required this.price,
    required this.status,
    required this.initials,
  });
}
