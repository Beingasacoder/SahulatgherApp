class WorkerRateClientModel {
  final int rating;
  final Set<String> selectedTags;
  final String feedback;

  const WorkerRateClientModel({
    this.rating = 4,
    this.selectedTags = const {
      'Punctual',
      'Agreed on Price',
    },
    this.feedback = '',
  });

  WorkerRateClientModel copyWith({
    int? rating,
    Set<String>? selectedTags,
    String? feedback,
  }) {
    return WorkerRateClientModel(
      rating: rating ?? this.rating,
      selectedTags: selectedTags ?? this.selectedTags,
      feedback: feedback ?? this.feedback,
    );
  }
}