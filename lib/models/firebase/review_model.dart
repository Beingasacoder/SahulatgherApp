import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String bookingId;
  final String clientId;
  final String workerId;
  final String clientName;
  final double rating;
  final String comment;
  final Timestamp? createdAt;

  const ReviewModel({
    required this.id,
    required this.bookingId,
    required this.clientId,
    required this.workerId,
    required this.clientName,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      id: doc.id,
      bookingId: data['bookingId'] ?? '',
      clientId: data['clientId'] ?? '',
      workerId: data['workerId'] ?? '',
      clientName: data['clientName'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      comment: data['comment'] ?? '',
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'bookingId': bookingId,
    'clientId': clientId,
    'workerId': workerId,
    'clientName': clientName,
    'rating': rating,
    'comment': comment,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
