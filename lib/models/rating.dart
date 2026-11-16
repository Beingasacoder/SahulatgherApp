class ReviewModel {
  final String providerName;
  final String serviceName;
  final int rating;
  final String comment;
  
  const ReviewModel({
    required this.providerName,
    required this.serviceName,
    required this.rating,
    required this.comment,
  });
}