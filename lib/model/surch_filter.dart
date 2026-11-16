class SearchFilters {
  final String? category;
  final String? location;
  final String? priceRange;
  final double? minRating;
  final bool verifiedOnly;
  final bool availableOnly;

  const SearchFilters({
    this.category,
    this.location,
    this.priceRange,
    this.minRating,
    this.verifiedOnly = false,
    this.availableOnly = false,
  });

  // Default empty filters
  static const SearchFilters none = SearchFilters();

  // Check whether any filter is selected
  bool get hasFilters {
    return category != null ||
        location != null ||
        priceRange != null ||
        minRating != null ||
        verifiedOnly ||
        availableOnly;
  }

  // Copy existing filters with updated values
  SearchFilters copyWith({
    String? category,
    String? location,
    String? priceRange,
    double? minRating,
    bool? verifiedOnly,
    bool? availableOnly,
    bool clearCategory = false,
    bool clearLocation = false,
    bool clearPriceRange = false,
    bool clearMinRating = false,
  }) {
    return SearchFilters(
      category: clearCategory ? null : category ?? this.category,
      location: clearLocation ? null : location ?? this.location,
      priceRange:
          clearPriceRange ? null : priceRange ?? this.priceRange,
      minRating: clearMinRating ? null : minRating ?? this.minRating,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      availableOnly: availableOnly ?? this.availableOnly,
    );
  }
}