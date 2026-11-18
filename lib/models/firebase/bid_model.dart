import 'package:cloud_firestore/cloud_firestore.dart';

enum BidStatus { pending, accepted, rejected }

class BidModel {
  final String id;
  final String bookingId;
  final String workerId;
  final String workerName;
  final double amount;
  final String timeSlot;
  final String description;
  final BidStatus status;
  final double? workerRating;
  final int? workerTotalJobs;
  final Timestamp? createdAt;

  const BidModel({
    required this.id,
    required this.bookingId,
    required this.workerId,
    required this.workerName,
    required this.amount,
    required this.timeSlot,
    required this.description,
    this.status = BidStatus.pending,
    this.workerRating,
    this.workerTotalJobs,
    this.createdAt,
  });

  factory BidModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BidModel(
      id: doc.id,
      bookingId: data['bookingId'] ?? '',
      workerId: data['workerId'] ?? '',
      workerName: data['workerName'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      timeSlot: data['timeSlot'] ?? '',
      description: data['description'] ?? '',
      status: BidStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'pending'),
        orElse: () => BidStatus.pending,
      ),
      workerRating: (data['workerRating'] as num?)?.toDouble(),
      workerTotalJobs: data['workerTotalJobs'] as int?,
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'bookingId': bookingId,
    'workerId': workerId,
    'workerName': workerName,
    'amount': amount,
    'timeSlot': timeSlot,
    'description': description,
    'status': status.name,
    if (workerRating != null) 'workerRating': workerRating,
    if (workerTotalJobs != null) 'workerTotalJobs': workerTotalJobs,
    'createdAt': FieldValue.serverTimestamp(),
  };

  BidModel copyWith({BidStatus? status}) => BidModel(
    id: id,
    bookingId: bookingId,
    workerId: workerId,
    workerName: workerName,
    amount: amount,
    timeSlot: timeSlot,
    description: description,
    status: status ?? this.status,
    workerRating: workerRating,
    workerTotalJobs: workerTotalJobs,
    createdAt: createdAt,
  );
}
