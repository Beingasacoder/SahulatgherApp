import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/firebase/platform_settings_model.dart';

final platformSettingsServiceProvider =
    Provider<PlatformSettingsService>((ref) => PlatformSettingsService());

final platformSettingsProvider =
    FutureProvider<PlatformSettingsModel>((ref) async {
  return ref.read(platformSettingsServiceProvider).getSettings();
});

class PlatformSettingsService {
  final FirebaseFirestore _db;
  PlatformSettingsService([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  PlatformSettingsModel? _cached;

  /// Reads settings/platform once per session and caches it in memory.
  Future<PlatformSettingsModel> getSettings({bool forceRefresh = false}) async {
    if (_cached != null && !forceRefresh) {
      return _cached!;
    }
    try {
      final doc = await _db.collection('settings').doc('platform').get();
      _cached = PlatformSettingsModel.fromMap(doc.data());
    } catch (_) {
      _cached ??= const PlatformSettingsModel();
    }
    return _cached!;
  }

  void clearCache() {
    _cached = null;
  }
}
