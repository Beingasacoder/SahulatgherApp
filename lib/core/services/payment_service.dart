import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sahulatgher/models/firebase/payment_model.dart';

class PaymentService {
  final _db = FirebaseFirestore.instance;
  CollectionReference get _col => _db.collection('payments');

  Future<String> recordPayment(PaymentModel payment) async {
    final doc = await _col.add(payment.toFirestore());
    return doc.id;
  }

  Stream<List<PaymentModel>> clientPayments(String clientId) {
    return _col
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(PaymentModel.fromFirestore).toList();
          list.sort((a, b) {
            final aTime = a.createdAt;
            final bTime = b.createdAt;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
          return list;
        });
  }

  Stream<List<PaymentModel>> workerPayments(String workerId) {
    return _col
        .where('workerId', isEqualTo: workerId)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(PaymentModel.fromFirestore).toList();
          list.sort((a, b) {
            final aTime = a.createdAt;
            final bTime = b.createdAt;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime);
          });
          return list;
        });
  }

  Future<void> markPaid(String paymentId) async {
    await _col.doc(paymentId).update({'status': 'paid'});
    // Also update booking payment status
  }
}
