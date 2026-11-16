class BookingChangeModel {
  final String serviceName;
  final String status;
  final String providerInitials;
  final String providerName;
  final String providerRating;
  final String providerRole;
  final String bookingDate;

  const BookingChangeModel({
    required this.serviceName,
    required this.status,
    required this.providerInitials,
    required this.providerName,
    required this.providerRating,
    required this.providerRole,
    required this.bookingDate,
  });
}

const bookingChangeData = BookingChangeModel(
  serviceName: 'Electrician Service',
  status: 'Confirmed',
  providerInitials: 'IS',
  providerName: 'Imran Sheikh',
  providerRating: '4.9',
  providerRole: 'Verified Electrician',
  bookingDate: 'Friday, 15 Nov 2024, 2:00 PM',
);

const List<String> cancellationReasons = [
  'Worker did not arrive on time',
  'Price is too high',
  'No longer needed',
  'Other reason',
];