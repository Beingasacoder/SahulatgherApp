class WorkerSubmitBidModel {
  final String price;
  final String message;
  final String duration;

  const WorkerSubmitBidModel({
    this.price = '',
    this.message = '',
    this.duration = 'Same Day',
  });

  WorkerSubmitBidModel copyWith({
    String? price,
    String? message,
    String? duration,
  }) {
    return WorkerSubmitBidModel(
      price: price ?? this.price,
      message: message ?? this.message,
      duration: duration ?? this.duration,
    );
  }
}
