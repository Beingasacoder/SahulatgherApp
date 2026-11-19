import 'package:sahulatgher/models/eletrition.dart';

class WorkerReviewModel {
  final String customerName;
  final String initials;
  final String rating;
  final String date;
  final String comment;

  const WorkerReviewModel({
    required this.customerName,
    required this.initials,
    required this.rating,
    required this.date,
    required this.comment,
  });
}

class WorkerDetailModel {
  final String name;
  final String initials;
  final String profession;
  final String rating;
  final String totalReviews;
  final String experience;
  final String completedJobs;
  final String price;
  final List<String> verificationBadges;
  final WorkerReviewModel review;

  const WorkerDetailModel({
    required this.name,
    required this.initials,
    required this.profession,
    required this.rating,
    required this.totalReviews,
    required this.experience,
    required this.completedJobs,
    required this.price,
    required this.verificationBadges,
    required this.review,
  });

  factory WorkerDetailModel.fromElectrician(ElectricianModel worker) {
    return WorkerDetailModel(
      name: worker.name,
      initials: worker.initial,
      profession: worker.category,
      rating: worker.rating,
      totalReviews: worker.jobs,
      experience: '5+ yrs',
      completedJobs: '${worker.jobs}+',
      price: worker.price,
      verificationBadges: const [
        'CNIC Verified',
        'Police Certified',
      ],
      review: const WorkerReviewModel(
        customerName: 'Ayesha Raza',
        initials: 'AR',
        rating: '5.0',
        date: 'Recent',
        comment: 'Very professional, polite and arrived on time.',
      ),
    );
  }
}

const workerDetail = WorkerDetailModel(
  name: 'Muhammad Asif',
  initials: 'MA',
  profession: 'Electrician',
  rating: '4.8',
  totalReviews: '216',
  experience: '7 yrs',
  completedJobs: '340+',
  price: '800',
  verificationBadges: [
    'CNIC Verified',
    'Police Certified',
  ],
  review: WorkerReviewModel(
    customerName: 'Ayesha Raza',
    initials: 'AR',
    rating: '5.0',
    date: '12 Aug 2024',
    comment:
        'The wiring work was completed on time and professionally. The price was also reasonable.',
  ),
);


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

class BusinessBookingData {
  static const bookings = [
    BusinessBooking(
      id: 'BK-101',
      workerName: 'Muhammad Ali',
      service: 'Electrician (Bijli Mistri)',
      date: '15 Aug 2024',
      shift: '15 Aug 2024',
      price: 'Rs 3,500',
      status: 'Completed',
      initials: 'MA',
    ),
    BusinessBooking(
      id: 'BK-102',
      workerName: 'Fatima Bibi',
      service: 'Maid (Kaam Wali)',
      date: 'Monthly Booking',
      shift: 'Monthly Booking',
      price: 'Rs 15,000',
      status: 'Completed',
      initials: 'FB',
    ),
    BusinessBooking(
      id: 'BK-103',
      workerName: 'Sajid Plumber',
      service: 'Plumber',
      date: '18 Aug 2024',
      shift: 'Full Day',
      price: 'Rs 4,000',
      status: 'Cancelled',
      initials: 'SP',
    ),
    BusinessBooking(
      id: 'BK-104',
      workerName: 'Ahmed Khan',
      service: 'Carpenter (Barhai)',
      date: '20 Aug 2024',
      shift: 'Morning',
      price: 'Rs 2,500',
      status: 'Completed',
      initials: 'AK',
    ),
  ];
}