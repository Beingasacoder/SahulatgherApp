import 'package:cloud_firestore/cloud_firestore.dart';

class SavedWorkerModel {
  final String workerId;
  final String name;
  final String? photoUrl;
  final String categoryName;
  final double rating;
  final int visitFee;
  final Timestamp? savedAt;

  const SavedWorkerModel({
    required this.workerId,
    required this.name,
    this.photoUrl,
    required this.categoryName,
    this.rating = 0.0,
    this.visitFee = 0,
    this.savedAt,
  });

  factory SavedWorkerModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return SavedWorkerModel(
      workerId: doc.id,
      name: (data['name'] as String?) ?? '',
      photoUrl: data['photoUrl'] as String?,
      categoryName: (data['categoryName'] as String?) ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      visitFee: (data['visitFee'] as num?)?.toInt() ?? 0,
      savedAt: data['savedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'categoryName': categoryName,
        'rating': rating,
        'visitFee': visitFee,
        'savedAt': savedAt ?? FieldValue.serverTimestamp(),
      };
}
