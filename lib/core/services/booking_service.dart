import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/booking_model.dart';

class BookingService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('bookings');

  Future<String> createBooking(BookingModel booking) async {
    final doc = await _col.add({
      ...booking.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Stream<List<BookingModel>> clientBookings(String clientId) {
    return _col
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(BookingModel.fromFirestore).toList());
  }

  Stream<List<BookingModel>> workerBookings(String workerId) {
    return _col
        .where('workerId', isEqualTo: workerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(BookingModel.fromFirestore).toList());
  }

  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    await _col.doc(bookingId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> assignWorker(
      String bookingId, String workerId, String workerName) async {
    await _col.doc(bookingId).update({
      'workerId': workerId,
      'workerName': workerName,
      'status': BookingStatus.confirmed.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<BookingModel?> getBooking(String bookingId) async {
    final doc = await _col.doc(bookingId).get();
    if (!doc.exists) return null;
    return BookingModel.fromFirestore(doc);
  }
}
