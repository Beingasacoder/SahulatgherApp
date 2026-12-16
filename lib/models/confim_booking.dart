class ConfirmBookingModel {
  final String? bookingId;
  final String? bookingNumber;
  final String? bookingStatus;
  final String source; // direct | job
  final String? jobId;
  final String? bidId;
  final String? workerId;
  final String workerName;
  final String workerInitials;
  final String? workerPhotoUrl;
  final String service;
  final String dateTime;
  final String address;
  final String paymentMethod;
  final int serviceCharge;
  final int platformFee;

  const ConfirmBookingModel({
    this.bookingId,
    this.bookingNumber,
    this.bookingStatus,
    this.source = 'direct',
    this.jobId,
    this.bidId,
    this.workerId,
    required this.workerName,
    required this.workerInitials,
    this.workerPhotoUrl,
    required this.service,
    required this.dateTime,
    required this.address,
    required this.paymentMethod,
    required this.serviceCharge,
    required this.platformFee,
  });

  int get total => serviceCharge + platformFee;

  ConfirmBookingModel copyWith({
    String? bookingId,
    String? bookingNumber,
    String? bookingStatus,
    String? source,
    String? jobId,
    String? bidId,
    String? workerId,
    String? workerName,
    String? workerInitials,
    String? workerPhotoUrl,
    String? service,
    String? dateTime,
    String? address,
    String? paymentMethod,
    int? serviceCharge,
    int? platformFee,
  }) {
    return ConfirmBookingModel(
      bookingId: bookingId ?? this.bookingId,
      bookingNumber: bookingNumber ?? this.bookingNumber,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      source: source ?? this.source,
      jobId: jobId ?? this.jobId,
      bidId: bidId ?? this.bidId,
      workerId: workerId ?? this.workerId,
      workerName: workerName ?? this.workerName,
      workerInitials: workerInitials ?? this.workerInitials,
      workerPhotoUrl: workerPhotoUrl ?? this.workerPhotoUrl,
      service: service ?? this.service,
      dateTime: dateTime ?? this.dateTime,
      address: address ?? this.address,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      platformFee: platformFee ?? this.platformFee,
    );
  }
}
