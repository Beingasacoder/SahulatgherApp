class BookingSuccessModel {
  final String workerName;
  final String dateTime;
  final String bookingId;
  final String message;

  const BookingSuccessModel({
    required this.workerName,
    required this.dateTime,
    required this.bookingId,
    required this.message,
  });
}

const bookingSuccessData = BookingSuccessModel(
  workerName: 'Muhammad Asif',
  dateTime: '5 Sep · 10:00 AM',
  bookingId: '#SG-48213',
  message:
      'Your booking is confirmed. Muhammad Asif is scheduled to arrive on 5 Sep at 10:00 AM.',
);
