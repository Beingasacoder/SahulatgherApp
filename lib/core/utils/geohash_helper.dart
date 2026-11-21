import 'package:dart_geohash/dart_geohash.dart';

class GeohashHelper {
  static final _hasher = GeoHasher();

  /// Encodes latitude and longitude into a geohash string.
  static String encode(double lat, double lng, {int precision = 9}) {
    return _hasher.encode(lat, lng, precision: precision);
  }

  /// Decodes geohash back to [longitude, latitude].
  static List<double> decode(String geohash) {
    return _hasher.decode(geohash);
  }

  /// Estimates approximate coordinates based on city and area in Pakistan.
  static Map<String, double> getCityCoordinates(String? city, [String? area]) {
    final c = (city ?? '').toLowerCase();
    final a = (area ?? '').toLowerCase();

    if (c.contains('karachi') ||
        a.contains('karachi') ||
        a.contains('gulshan') ||
        a.contains('clifton') ||
        a.contains('korangi') ||
        a.contains('nazimabad')) {
      return {'lat': 24.8607, 'lng': 67.0011};
    }
    if (c.contains('islamabad') || a.contains('islamabad')) {
      return {'lat': 33.6844, 'lng': 73.0479};
    }
    if (c.contains('rawalpindi') || a.contains('pindi')) {
      return {'lat': 33.5651, 'lng': 73.0169};
    }
    if (c.contains('faisalabad')) {
      return {'lat': 31.4504, 'lng': 73.1350};
    }
    if (c.contains('multan')) {
      return {'lat': 30.1575, 'lng': 71.5249};
    }
    if (c.contains('peshawar')) {
      return {'lat': 34.0151, 'lng': 71.5249};
    }
    if (c.contains('quetta')) {
      return {'lat': 30.1798, 'lng': 66.9750};
    }
    if (a.contains('dha')) {
      return {'lat': 31.4800, 'lng': 74.3900};
    }
    if (a.contains('gulberg')) {
      return {'lat': 31.5204, 'lng': 74.3587};
    }
    // Lahore default
    return {'lat': 31.4697, 'lng': 74.2728};
  }

  /// Builds a complete location map with lat, lng, and geohash.
  static Map<String, dynamic> buildLocationData({
    required double lat,
    required double lng,
    int precision = 9,
  }) {
    final hash = encode(lat, lng, precision: precision);
    return {
      'lat': lat,
      'lng': lng,
      'geohash': hash,
    };
  }
}
