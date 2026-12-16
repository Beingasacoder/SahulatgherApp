import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

class LocationResult {
  final bool granted;
  final double? latitude;
  final double? longitude;
  final String status;

  const LocationResult({
    required this.granted,
    this.latitude,
    this.longitude,
    required this.status,
  });
}

class LocationNativeService {
  static const MethodChannel _channel =
      MethodChannel('com.example.sahulatgher/location');

  /// Requests the device native location permission and retrieves current coordinates.
  static Future<LocationResult> requestLocation() async {
    try {
      final res = await _channel
          .invokeMapMethod<String, dynamic>('requestLocationPermission');
      if (res != null) {
        final status = res['status']?.toString() ?? 'denied';
        final isGranted = status == 'granted';
        final lat = (res['latitude'] as num?)?.toDouble();
        final lng = (res['longitude'] as num?)?.toDouble();

        return LocationResult(
          granted: isGranted,
          latitude: lat,
          longitude: lng,
          status: status,
        );
      }
      return const LocationResult(
        granted: false,
        status: 'null_response',
      );
    } catch (e) {
      return LocationResult(
        granted: false,
        status: 'error: $e',
      );
    }
  }

  /// Opens WhatsApp chat directly for [phone] with an optional pre-filled [message].
  static Future<bool> openWhatsApp(String phone, {String? message}) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final normalized =
        digits.startsWith('0') ? '92${digits.substring(1)}' : digits;
    final encoded = Uri.encodeComponent(
      message ?? 'Assalam o Alaikum, I need help with SahulatGhar.',
    );
    final url = 'https://wa.me/$normalized?text=$encoded';
    try {
      final ok = await _channel.invokeMethod<bool>('openUrl', {'url': url});
      return ok == true;
    } catch (_) {
      return false;
    }
  }

  /// Reverse-geocodes [lat], [lng] into human-readable address components.
  static Future<({String fullAddress, String area, String city})?>
      reverseGeocode(double lat, double lng) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
      );
      final req = await client.getUrl(uri);
      req.headers.set('User-Agent', 'SahulatGharApp/1.0');
      req.headers.set('Accept', 'application/json');
      req.headers.set('Accept-Language', 'en');
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>?;
        if (json != null) {
          final addr = json['address'] as Map<String, dynamic>? ?? {};
          final house = (addr['house_number'] ?? '').toString().trim();
          final place =
              (addr['amenity'] ?? addr['building'] ?? '').toString().trim();
          final road = (addr['road'] ??
                  addr['pedestrian'] ??
                  addr['residential'] ??
                  '')
              .toString()
              .trim();
          final street = [house, road].where((s) => s.isNotEmpty).join(' ');
          final area = (addr['suburb'] ??
                  addr['neighbourhood'] ??
                  addr['quarter'] ??
                  addr['city_district'] ??
                  '')
              .toString()
              .trim();
          final city = (addr['city'] ??
                  addr['town'] ??
                  addr['village'] ??
                  addr['state_district'] ??
                  addr['state'] ??
                  '')
              .toString()
              .trim();

          final parts = [
            if (place.isNotEmpty) place,
            if (street.isNotEmpty && street != place) street,
            if (area.isNotEmpty && area != street && area != place) area,
            if (city.isNotEmpty && city != area) city,
          ];
          final full = parts.isNotEmpty
              ? parts.join(', ')
              : (json['display_name']?.toString().trim() ?? '');
          if (full.isNotEmpty || area.isNotEmpty || city.isNotEmpty) {
            return (fullAddress: full, area: area, city: city);
          }
        }
      }
    } catch (_) {}

    // Backup reverse-geocode if Nominatim is rate-limited or unreachable.
    try {
      final backupUri = Uri.parse(
        'https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$lat&longitude=$lng&localityLanguage=en',
      );
      final req = await client.getUrl(backupUri);
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>?;
        if (json != null) {
          final area = (json['locality'] ?? '').toString().trim();
          final city = (json['city'] ??
                  json['principalSubdivision'] ??
                  '')
              .toString()
              .trim();
          final parts = [
            if (area.isNotEmpty) area,
            if (city.isNotEmpty && city != area) city,
          ];
          final full = parts.join(', ');
          if (full.isNotEmpty || area.isNotEmpty || city.isNotEmpty) {
            return (fullAddress: full, area: area, city: city);
          }
        }
      }
    } catch (_) {
    } finally {
      client.close(force: true);
    }
    return null;
  }

  /// Opens the phone dialer for [phone].
  static Future<bool> dialPhone(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    try {
      final ok =
          await _channel.invokeMethod<bool>('openUrl', {'url': 'tel:$clean'});
      return ok == true;
    } catch (_) {
      return false;
    }
  }
}
