import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahulatgher/core/services/platform_settings_service.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';

final categoryCacheServiceProvider = Provider<CategoryCacheService>((ref) {
  return CategoryCacheService(
    settingsService: ref.read(platformSettingsServiceProvider),
  );
});

/// Watches settings/platform.categoriesVersion in real time and invalidates
/// SharedPreferences cache whenever the version changes.
final categoriesVersionStreamProvider = StreamProvider<int>((ref) {
  final service = ref.read(categoryCacheServiceProvider);
  return service.watchCategoriesVersion().asyncMap((version) async {
    await service.invalidateCacheIfVersionChanged(version);
    return version;
  });
});

/// Streams all top-level categories (including active: false overrides so
/// default categories disabled in Admin Panel are hidden), updating in real time.
final allMainCategoriesStreamProvider =
    StreamProvider<List<CategoryFirebaseModel>>((ref) {
  ref.watch(categoriesVersionStreamProvider);
  return ref.read(categoryCacheServiceProvider).watchAllMainCategories();
});

/// Live stream of active top-level Firestore categories.
final mainCategoriesProvider =
    StreamProvider<List<CategoryFirebaseModel>>((ref) {
  ref.watch(categoriesVersionStreamProvider);
  return ref
      .read(categoryCacheServiceProvider)
      .watchAllMainCategories()
      .map((list) => list.where((c) => c.active).toList());
});

class CategoryCacheService {
  static const _cacheKey = 'cached_main_categories_v1';
  static const _versionKey = 'cached_categories_version';

  final FirebaseFirestore _db;
  final PlatformSettingsService _settingsService;
  final Map<String, List<CategoryFirebaseModel>> _subcategoriesCache = {};

  CategoryCacheService({
    FirebaseFirestore? db,
    required PlatformSettingsService settingsService,
  })  : _db = db ?? FirebaseFirestore.instance,
        _settingsService = settingsService;

  Stream<int> watchCategoriesVersion() {
    return _db
        .collection('settings')
        .doc('platform')
        .snapshots()
        .map((doc) => (doc.data()?['categoriesVersion'] as num?)?.toInt() ?? 1);
  }

  Future<void> invalidateCacheIfVersionChanged(int targetVersion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedVersion = prefs.getInt(_versionKey);
      if (savedVersion != null && savedVersion != targetVersion) {
        await prefs.remove(_cacheKey);
        await prefs.setInt(_versionKey, targetVersion);
        _subcategoriesCache.clear();
      }
    } catch (_) {}
  }

  Stream<List<CategoryFirebaseModel>> watchAllMainCategories() {
    return _db.collection('categories').snapshots().asyncMap((snap) async {
      final mainCats = snap.docs
          .map(CategoryFirebaseModel.fromFirestore)
          .where((c) => c.parentId == null || c.parentId!.isEmpty)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      final activeCats = mainCats.where((c) => c.active).toList();
      if (activeCats.isNotEmpty) {
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            _cacheKey,
            jsonEncode(activeCats.map((c) => c.toJson()).toList()),
          );
        } catch (_) {}
      }
      return mainCats;
    });
  }

  /// Returns cached main categories if categoriesVersion matches; otherwise reloads from Firestore.
  Future<List<CategoryFirebaseModel>> getMainCategories() async {
    final settings =
        await _settingsService.getSettings(forceRefresh: true);
    final targetVersion = settings.categoriesVersion;
    final prefs = await SharedPreferences.getInstance();
    final savedVersion = prefs.getInt(_versionKey);
    final savedJson = prefs.getString(_cacheKey);

    if (savedVersion != null && savedVersion != targetVersion) {
      await prefs.remove(_cacheKey);
      _subcategoriesCache.clear();
    } else if (savedVersion == targetVersion &&
        savedJson != null &&
        savedJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedJson) as List<dynamic>;
        return decoded
            .map((e) => CategoryFirebaseModel.fromJson(
                  (e as Map<String, dynamic>)['id'] as String? ?? '',
                  e,
                ))
            .where((c) => c.active)
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      } catch (_) {}
    }

    try {
      final snap = await _db
          .collection('categories')
          .where('active', isEqualTo: true)
          .orderBy('sortOrder')
          .get();

      final mainCats = snap.docs
          .map(CategoryFirebaseModel.fromFirestore)
          .where((c) => c.parentId == null || c.parentId!.isEmpty)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      await prefs.setInt(_versionKey, targetVersion);
      if (mainCats.isNotEmpty) {
        await prefs.setString(
          _cacheKey,
          jsonEncode(mainCats.map((c) => c.toJson()).toList()),
        );
      }
      return mainCats;
    } catch (_) {
      return [];
    }
  }

  /// Lazily loads subcategories by parentId and caches in memory for the session.
  Future<List<CategoryFirebaseModel>> getSubcategories(String parentId) async {
    if (_subcategoriesCache.containsKey(parentId)) {
      return _subcategoriesCache[parentId]!;
    }
    try {
      final snap = await _db
          .collection('categories')
          .where('parentId', isEqualTo: parentId)
          .where('active', isEqualTo: true)
          .orderBy('sortOrder')
          .get();
      final subs = snap.docs.map(CategoryFirebaseModel.fromFirestore).toList();
      _subcategoriesCache[parentId] = subs;
      return subs;
    } catch (_) {
      return [];
    }
  }
}
