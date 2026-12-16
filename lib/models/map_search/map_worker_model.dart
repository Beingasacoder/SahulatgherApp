class MapWorkerModel {
  final String id;
  final String name;
  final String initial;
  final String profession;
  final String? urduProfession;
  final double distanceKm;
  final double rating;
  final int reviewsCount;
  final int pricePerVisit;
  final bool hasCnicVerified;
  final bool isOnline;
  final double relativeX; // Normalized X coordinate on map (0.0 to 1.0)
  final double relativeY; // Normalized Y coordinate on map (0.0 to 1.0)
  final double? lat;
  final double? lng;
  final String? phone;
  final String? photoUrl;
  final List<String> categoryKeywords;

  const MapWorkerModel({
    required this.id,
    required this.name,
    required this.initial,
    required this.profession,
    this.urduProfession,
    required this.distanceKm,
    required this.rating,
    required this.reviewsCount,
    required this.pricePerVisit,
    this.hasCnicVerified = false,
    this.isOnline = true,
    required this.relativeX,
    required this.relativeY,
    this.lat,
    this.lng,
    this.phone,
    this.photoUrl,
    this.categoryKeywords = const [],
  });

  String formattedDistance(bool isUrdu) {
    if (distanceKm >= 999) {
      return isUrdu ? 'فاصلہ دستیاب نہیں' : 'Distance N/A';
    }
    return isUrdu ? '$distanceKm کلومیٹر دور' : '$distanceKm km away';
  }

  String localizedProfession(bool isUrdu) {
    if (isUrdu && urduProfession != null && urduProfession!.isNotEmpty) {
      return urduProfession!;
    }
    return profession;
  }
}
