import 'package:latlong2/latlong.dart';

class BookingTrackingModel {
  final String bookingId;
  final String workerName;
  final String workerCategory;
  final String workerUrduCategory;
  final String workerRating;
  final String workerImage;
  final String workerPhone;
  final LatLng workerLocation;
  final LatLng customerLocation;
  final int currentStep; // 0: Request Sent, 1: Worker Assigned, 2: On the Way, 3: Arrived, 4: Work Started
  final String estimatedTime;

  const BookingTrackingModel({
    required this.bookingId,
    required this.workerName,
    required this.workerCategory,
    this.workerUrduCategory = 'بجلی مستری (الیکٹریشن)',
    required this.workerRating,
    required this.workerImage,
    this.workerPhone = '+923001234567',
    required this.workerLocation,
    required this.customerLocation,
    required this.currentStep,
    required this.estimatedTime,
  });

  BookingTrackingModel copyWith({
    String? bookingId,
    String? workerName,
    String? workerCategory,
    String? workerUrduCategory,
    String? workerRating,
    String? workerImage,
    String? workerPhone,
    LatLng? workerLocation,
    LatLng? customerLocation,
    int? currentStep,
    String? estimatedTime,
  }) {
    return BookingTrackingModel(
      bookingId: bookingId ?? this.bookingId,
      workerName: workerName ?? this.workerName,
      workerCategory: workerCategory ?? this.workerCategory,
      workerUrduCategory: workerUrduCategory ?? this.workerUrduCategory,
      workerRating: workerRating ?? this.workerRating,
      workerImage: workerImage ?? this.workerImage,
      workerPhone: workerPhone ?? this.workerPhone,
      workerLocation: workerLocation ?? this.workerLocation,
      customerLocation: customerLocation ?? this.customerLocation,
      currentStep: currentStep ?? this.currentStep,
      estimatedTime: estimatedTime ?? this.estimatedTime,
    );
  }
}

const List<String> bookingTrackingSteps = [
  'Request Sent',
  'Worker Assigned',
  'On the Way',
  'Arrived',
  'Work Started',
];

const BookingTrackingModel demoTracking = BookingTrackingModel(
  bookingId: '1234',
  workerName: 'Muhammad Ali',
  workerCategory: 'Bijli Mistri (Electrician)',
  workerUrduCategory: 'بجلی مستری (الیکٹریشن)',
  workerRating: '4.8',
  workerImage: 'assets/images/Profile/profile.png',
  workerPhone: '+923001234567',
  workerLocation: LatLng(31.5204, 74.3587),
  customerLocation: LatLng(31.5100, 74.3440),
  currentStep: 2,
  estimatedTime: '15 min',
);
