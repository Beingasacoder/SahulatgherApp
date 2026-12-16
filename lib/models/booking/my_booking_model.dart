class MyBookingModel {
  final String? id;
  final bool isJob;
  final String rawStatus;
  final String title;
  final String urduTitle;
  final String name;
  final String initial;
  final String date;
  final String urduDate;
  final String time;
  final String location;
  final String urduLocation;
  final String status;
  final String urduStatus;

  const MyBookingModel({
    this.id,
    this.isJob = false,
    this.rawStatus = '',
    required this.title,
    required this.urduTitle,
    required this.name,
    required this.initial,
    required this.date,
    required this.urduDate,
    required this.time,
    required this.location,
    required this.urduLocation,
    required this.status,
    required this.urduStatus,
  });
}

const List<MyBookingModel> demoBookings = [];
