
import 'package:latlong2/latlong.dart';

class BookingTrackingModel {
  final String bookingId;
  final String workerName;
  final String workerCategory;
  final String workerRating;
  final String workerImage;
  final LatLng workerLocation;
  final LatLng customerLocation;
  final int currentStep;
  final String estimatedTime;

  const BookingTrackingModel({
    required this.bookingId,
    required this.workerName,
    required this.workerCategory,
    required this.workerRating,
    required this.workerImage,
    required this.workerLocation,
    required this.customerLocation,
    required this.currentStep,
    required this.estimatedTime,
  });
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
  workerCategory: 'Electrician',
  workerRating: '4.8',
  workerImage: 'assets/images/Profile/profile.png',
  workerLocation: LatLng(29.4010, 71.6900),
  customerLocation: LatLng(29.3956, 71.6836),
  currentStep: 2,
  estimatedTime: '15 min',
);
