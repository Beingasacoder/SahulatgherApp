class BookingChangeModel {
  final String serviceName;
  final String urduServiceName;
  final String status;
  final String urduStatus;
  final String providerInitials;
  final String providerName;
  final String urduProviderName;
  final String providerRating;
  final String providerRole;
  final String urduProviderRole;
  final String bookingDate;
  final String urduBookingDate;

  const BookingChangeModel({
    required this.serviceName,
    required this.urduServiceName,
    required this.status,
    required this.urduStatus,
    required this.providerInitials,
    required this.providerName,
    required this.urduProviderName,
    required this.providerRating,
    required this.providerRole,
    required this.urduProviderRole,
    required this.bookingDate,
    required this.urduBookingDate,
  });
}

const bookingChangeData = BookingChangeModel(
  serviceName: 'Electrician Service',
  urduServiceName: 'الیکٹریشن سروس',
  status: 'Active',
  urduStatus: 'فعال',
  providerInitials: 'IS',
  providerName: 'Imran Sheikh',
  urduProviderName: 'عمران شیخ',
  providerRating: '4.9',
  providerRole: 'Verified Electrician',
  urduProviderRole: 'تصدیق شدہ الیکٹریشن',
  bookingDate: 'Friday, 15 Nov 2024, 2:00 PM',
  urduBookingDate: 'جمعہ، 15 نومبر 2024، 2:00 PM',
);

const List<String> cancellationReasons = [
  'Worker did not arrive on time',
  'Price is too high',
  'No longer needed',
  'Other reason',
];

const List<String> urduCancellationReasons = [
  'ورکر وقت پر نہیں آیا',
  'ریٹ زیادہ ہے',
  'ضرورت نہیں رہی',
  'کوئی اور وجہ',
];
