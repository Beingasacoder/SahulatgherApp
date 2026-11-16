
class ConfirmBookingModel {
  final String workerName;
  final String workerInitials;
  final String service;
  final String dateTime;
  final String address;
  final String paymentMethod;
  final int serviceCharge;
  final int platformFee;

  const ConfirmBookingModel({
    required this.workerName,
    required this.workerInitials,
    required this.service,
    required this.dateTime,
    required this.address,
    required this.paymentMethod,
    required this.serviceCharge,
    required this.platformFee,
  });

  int get total => serviceCharge + platformFee;
}

const confirmBookingData = ConfirmBookingModel(
  workerName: 'Muhammad Asif',
  workerInitials: 'MA',
  service: 'Electrician',
  dateTime: '5 Sep · 10:00 AM',
  address: 'House 12, DHA Phase 5, Lahore',
  paymentMethod: 'Cash on completion',
  serviceCharge: 800,
  platformFee: 50,
);
