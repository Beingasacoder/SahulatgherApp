class WorkerBookingDetailModel {
  final String bookingId;
  final String customerName;
  final String? urduCustomerName;
  final String customerPhone;
  final String location;
  final String? urduLocation;
  final String service;
  final String? urduService;
  final String scheduledTime;
  final String? urduScheduledTime;
  final String agreedPrice;
  final List<WorkerBookingTimelineModel> timeline;

  const WorkerBookingDetailModel({
    required this.bookingId,
    required this.customerName,
    this.urduCustomerName,
    required this.customerPhone,
    required this.location,
    this.urduLocation,
    required this.service,
    this.urduService,
    required this.scheduledTime,
    this.urduScheduledTime,
    required this.agreedPrice,
    required this.timeline,
  });
}

class WorkerBookingTimelineModel {
  final String time;
  final String label;
  final String? urduLabel;
  final bool hasConnector;
  final List<String> photos;

  const WorkerBookingTimelineModel({
    required this.time,
    required this.label,
    this.urduLabel,
    required this.hasConnector,
    this.photos = const [],
  });
}

// Nav Big modal

enum WorkerBidStatus {
  newBid,
  accepted,
  rejected,
}

class WorkerBidModel {
  final String id;
  final String clientInitials;
  final String clientName;
  final double rating;
  final bool isVerified;
  final WorkerBidStatus status;
  final String amount;
  final String submittedTime;
  final String note;

  const WorkerBidModel({
    required this.id,
    required this.clientInitials,
    required this.clientName,
    required this.rating,
    required this.isVerified,
    required this.status,
    required this.amount,
    required this.submittedTime,
    required this.note,
  });

  WorkerBidModel copyWith({
    WorkerBidStatus? status,
  }) {
    return WorkerBidModel(
      id: id,
      clientInitials: clientInitials,
      clientName: clientName,
      rating: rating,
      isVerified: isVerified,
      status: status ?? this.status,
      amount: amount,
      submittedTime: submittedTime,
      note: note,
    );
  }
}
