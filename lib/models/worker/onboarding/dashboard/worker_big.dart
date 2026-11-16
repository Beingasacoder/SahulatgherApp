enum WorkerBidStatus { newBid, accepted, rejected }

class WorkerBidModel {
  final String id;
  final String clientInitials;
  final String clientName;
  final double rating;
  final bool isVerified;
  final WorkerBidStatus status;
  final String amount;
  final String submittedTime;
  final String note;

  const WorkerBidModel({
    required this.id,
    required this.clientInitials,
    required this.clientName,
    required this.rating,
    required this.isVerified,
    required this.status,
    required this.amount,
    required this.submittedTime,
    required this.note,
  });

  WorkerBidModel copyWith({WorkerBidStatus? status}) {
    return WorkerBidModel(
      id: id,
      clientInitials: clientInitials,
      clientName: clientName,
      rating: rating,
      isVerified: isVerified,
      status: status ?? this.status,
      amount: amount,
      submittedTime: submittedTime,
      note: note,
    );
  }
}
