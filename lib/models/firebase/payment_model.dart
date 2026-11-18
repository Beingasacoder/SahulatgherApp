import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String id;
  final String bookingId;
  final String clientId;
  final String workerId;
  final String workerName;
  final String serviceName;
  final double amount;
  final String status; // 'pending', 'paid'
  final String method; // 'cash', 'bank'
  final Timestamp? createdAt;

  const PaymentModel({
    required this.id,
    required this.bookingId,
    required this.clientId,
    required this.workerId,
    required this.workerName,
    required this.serviceName,
    required this.amount,
    this.status = 'pending',
    this.method = 'cash',
    this.createdAt,
  });

  factory PaymentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentModel(
      id: doc.id,
      bookingId: data['bookingId'] ?? '',
      clientId: data['clientId'] ?? '',
      workerId: data['workerId'] ?? '',
      workerName: data['workerName'] ?? '',
      serviceName: data['serviceName'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      method: data['method'] ?? 'cash',
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'bookingId': bookingId,
    'clientId': clientId,
    'workerId': workerId,
    'workerName': workerName,
    'serviceName': serviceName,
    'amount': amount,
    'status': status,
    'method': method,
    'createdAt': FieldValue.serverTimestamp(),
  };

  bool get isPaid => status == 'paid';
}
