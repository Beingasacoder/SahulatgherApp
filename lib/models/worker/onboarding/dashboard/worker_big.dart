import 'package:cloud_firestore/cloud_firestore.dart';

enum WorkerBidStatus {
  newBid,
  accepted,
  rejected;

  static WorkerBidStatus fromString(String? val) {
    switch (val?.toLowerCase().trim()) {
      case 'accepted':
        return WorkerBidStatus.accepted;
      case 'rejected':
        return WorkerBidStatus.rejected;
      case 'newbid':
      case 'new_bid':
      case 'pending':
      default:
        return WorkerBidStatus.newBid;
    }
  }

  String toDbString() {
    switch (this) {
      case WorkerBidStatus.accepted:
        return 'accepted';
      case WorkerBidStatus.rejected:
        return 'rejected';
      case WorkerBidStatus.newBid:
        return 'pending';
    }
  }
}

class WorkerBidModel {
  final String id;
  final String jobId;
  final String jobTitle;
  final String clientInitials;
  final String clientName;
  final double rating;
  final bool isVerified;
  final WorkerBidStatus status;
  final String amount;
  final String submittedTime;
  final String? urduSubmittedTime;
  final String note;
  final String? urduNote;
  final String? clientPhone;
  final DateTime? createdAt;

  const WorkerBidModel({
    required this.id,
    this.jobId = '',
    this.jobTitle = 'Electrical Repair Needed',
    required this.clientInitials,
    required this.clientName,
    required this.rating,
    required this.isVerified,
    required this.status,
    required this.amount,
    required this.submittedTime,
    this.urduSubmittedTime,
    required this.note,
    this.urduNote,
    this.clientPhone,
    this.createdAt,
  });

  factory WorkerBidModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return WorkerBidModel.fromMap(data, doc.id);
  }

  factory WorkerBidModel.fromMap(Map<String, dynamic> data, String id) {
    final clientName = data['clientName'] as String? ?? 'Client';
    final initials = (data['clientInitials'] as String?)?.isNotEmpty == true
        ? data['clientInitials'] as String
        : (clientName.trim().isNotEmpty
            ? clientName
                .trim()
                .split(' ')
                .map((e) => e.isNotEmpty ? e[0] : '')
                .take(2)
                .join()
                .toUpperCase()
            : 'CL');

    final rawAmount = data['amount'];
    final displayAmount = rawAmount is num
        ? 'Rs ${rawAmount.toInt()}'
        : (rawAmount?.toString() ?? 'Rs 0');

    return WorkerBidModel(
      id: id,
      jobId: data['jobId'] as String? ?? data['bookingId'] as String? ?? '',
      jobTitle: data['jobTitle'] as String? ?? 'Electrical Repair Needed',
      clientInitials: initials,
      clientName: clientName,
      rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
      isVerified: data['isVerified'] as bool? ?? true,
      status: WorkerBidStatus.fromString(data['status'] as String?),
      amount: displayAmount,
      submittedTime: data['submittedTime'] as String? ?? 'Submitted recently',
      urduSubmittedTime: data['urduSubmittedTime'] as String?,
      note: data['note'] as String? ?? data['description'] as String? ?? '',
      urduNote: data['urduNote'] as String?,
      clientPhone: data['clientPhone'] as String?,
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'jobId': jobId,
        'jobTitle': jobTitle,
        'clientName': clientName,
        'clientInitials': clientInitials,
        'rating': rating,
        'isVerified': isVerified,
        'status': status.toDbString(),
        'amount': amount,
        'submittedTime': submittedTime,
        if (urduSubmittedTime != null) 'urduSubmittedTime': urduSubmittedTime,
        'note': note,
        if (urduNote != null) 'urduNote': urduNote,
        if (clientPhone != null) 'clientPhone': clientPhone,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  WorkerBidModel copyWith({
    String? id,
    String? jobId,
    String? jobTitle,
    String? clientInitials,
    String? clientName,
    double? rating,
    bool? isVerified,
    WorkerBidStatus? status,
    String? amount,
    String? submittedTime,
    String? urduSubmittedTime,
    String? note,
    String? urduNote,
    String? clientPhone,
    DateTime? createdAt,
  }) {
    return WorkerBidModel(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      jobTitle: jobTitle ?? this.jobTitle,
      clientInitials: clientInitials ?? this.clientInitials,
      clientName: clientName ?? this.clientName,
      rating: rating ?? this.rating,
      isVerified: isVerified ?? this.isVerified,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      submittedTime: submittedTime ?? this.submittedTime,
      urduSubmittedTime: urduSubmittedTime ?? this.urduSubmittedTime,
      note: note ?? this.note,
      urduNote: urduNote ?? this.urduNote,
      clientPhone: clientPhone ?? this.clientPhone,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
