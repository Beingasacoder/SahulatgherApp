import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus { pending, confirmed, inProgress, completed, cancelled }

class BookingModel {
  final String id;
  final String clientId;
  final String? workerId;
  final String service;
  final String address;
  final String date;
  final String time;
  final BookingStatus status;
  final double amount;
  final String paymentStatus; // 'pending', 'paid'
  final String? clientName;
  final String? workerName;
  final String? notes;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const BookingModel({
    required this.id,
    required this.clientId,
    this.workerId,
    required this.service,
    required this.address,
    required this.date,
    required this.time,
    this.status = BookingStatus.pending,
    this.amount = 0,
    this.paymentStatus = 'pending',
    this.clientName,
    this.workerName,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      workerId: data['workerId'],
      service: data['service'] ?? '',
      address: data['address'] ?? '',
      date: data['date'] ?? '',
      time: data['time'] ?? '',
      status: BookingStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'pending'),
        orElse: () => BookingStatus.pending,
      ),
      amount: (data['amount'] ?? 0).toDouble(),
      paymentStatus: data['paymentStatus'] ?? 'pending',
      clientName: data['clientName'],
      workerName: data['workerName'],
      notes: data['notes'],
      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'clientId': clientId,
    if (workerId != null) 'workerId': workerId,
    'service': service,
    'address': address,
    'date': date,
    'time': time,
    'status': status.name,
    'amount': amount,
    'paymentStatus': paymentStatus,
    if (clientName != null) 'clientName': clientName,
    if (workerName != null) 'workerName': workerName,
    if (notes != null) 'notes': notes,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  BookingModel copyWith({
    String? workerId,
    BookingStatus? status,
    String? workerName,
    double? amount,
    String? paymentStatus,
  }) {
    return BookingModel(
      id: id,
      clientId: clientId,
      workerId: workerId ?? this.workerId,
      service: service,
      address: address,
      date: date,
      time: time,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      clientName: clientName,
      workerName: workerName ?? this.workerName,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
