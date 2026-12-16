import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/services/worker_service.dart';
import 'package:sahulatgher/core/utils/geohash_helper.dart';
import 'package:sahulatgher/models/map_search/map_worker_model.dart';

const LatLng kDefaultMapCenter = LatLng(31.5204, 74.3587);

class MapSearchState {
  final int selectedFilterIndex; // 0: Nearby, 1: Available, 2: Rating 4+
  final String searchQuery;
  final String? selectedWorkerId;
  final String? categoryFilter;
  final List<MapWorkerModel> allWorkers;
  final LatLng center;
  final bool isLoading;

  const MapSearchState({
    this.selectedFilterIndex = 0,
    this.searchQuery = '',
    this.selectedWorkerId,
    this.categoryFilter,
    this.allWorkers = const [],
    this.center = kDefaultMapCenter,
    this.isLoading = false,
  });

  MapSearchState copyWith({
    int? selectedFilterIndex,
    String? searchQuery,
    String? selectedWorkerId,
    String? categoryFilter,
    bool clearCategoryFilter = false,
    List<MapWorkerModel>? allWorkers,
    LatLng? center,
    bool? isLoading,
  }) {
    return MapSearchState(
      selectedFilterIndex: selectedFilterIndex ?? this.selectedFilterIndex,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedWorkerId: selectedWorkerId ?? this.selectedWorkerId,
      categoryFilter:
          clearCategoryFilter ? null : (categoryFilter ?? this.categoryFilter),
      allWorkers: allWorkers ?? this.allWorkers,
      center: center ?? this.center,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  List<MapWorkerModel> get filteredWorkers {
    var list = List<MapWorkerModel>.from(allWorkers);

    if (categoryFilter != null && categoryFilter!.trim().isNotEmpty) {
      final cat = categoryFilter!.toLowerCase().trim();
      list = list.where((w) {
        final haystack = [
          w.profession.toLowerCase(),
          ...w.categoryKeywords.map((k) => k.toLowerCase()),
        ].join(' ');
        if (haystack.contains(cat)) return true;

        const groups = [
          ['electric', 'bijli', 'wiring'],
          ['plumb', 'pipe', 'water', 'sanitary'],
          ['carpent', 'barhai', 'wood', 'furniture'],
          ['paint', 'rang'],
          ['maid', 'kaam wali', 'clean', 'safai', 'house'],
          ['ac', 'refriger', 'cooling', 'hvac'],
          ['driver', 'gaari', 'car'],
          ['cook', 'bawarchi', 'chef', 'kitchen'],
        ];
        for (final group in groups) {
          if (group.any((k) => cat.contains(k)) &&
              group.any((k) => haystack.contains(k))) {
            return true;
          }
        }
        return false;
      }).toList();
    }

    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      list = list.where((w) {
        return w.name.toLowerCase().contains(q) ||
            w.profession.toLowerCase().contains(q) ||
            (w.urduProfession != null && w.urduProfession!.contains(q));
      }).toList();
    }

    switch (selectedFilterIndex) {
      case 1:
        list = list.where((w) => w.isOnline).toList();
        break;
      case 2:
        list = list.where((w) => w.rating >= 4.5).toList();
        break;
      case 0:
      default:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
        break;
    }

    return list;
  }
}

class MapSearchNotifier extends AutoDisposeNotifier<MapSearchState> {
  @override
  MapSearchState build() {
    final addr = ref.watch(defaultAddressProvider);
    final userCenter = (addr != null && addr.lat != 0 && addr.lng != 0)
        ? LatLng(addr.lat, addr.lng)
        : kDefaultMapCenter;

    Future.microtask(() async {
      await _loadNearbyWorkers(userCenter, addr?.geohash ?? '');
      await useLiveGps();
    });

    return MapSearchState(center: userCenter);
  }

  Future<LatLng?> useLiveGps() async {
    final res = await LocationNativeService.requestLocation();
    if (!res.granted || res.latitude == null || res.longitude == null) {
      return null;
    }
    final live = LatLng(res.latitude!, res.longitude!);
    state = state.copyWith(center: live);
    final gh = GeohashHelper.encode(live.latitude, live.longitude);
    await _loadNearbyWorkers(live, gh);
    return live;
  }

  Future<void> _loadNearbyWorkers(LatLng userCenter, String geohash) async {
    state = state.copyWith(isLoading: true);
    try {
      final service = ref.read(workerServiceProvider);
      final prefix = geohash.length >= 4 ? geohash.substring(0, 4) : '';
      var workers = await service.queryNearbyApprovedWorkers(
        geohashPrefix: prefix,
        limit: 30,
      );
      if (workers.isEmpty && prefix.isNotEmpty) {
        workers = await service.queryNearbyApprovedWorkers(
          geohashPrefix: '',
          limit: 30,
        );
      }

      const dist = Distance();
      final mapped = workers.map((w) {
        final wLat = w.lat;
        final wLng = w.lng;
        final hasCoords =
            wLat != null && wLng != null && wLat != 0 && wLng != 0;
        final km = hasCoords
            ? double.parse(
                dist
                    .as(LengthUnit.Kilometer, userCenter, LatLng(wLat, wLng))
                    .toStringAsFixed(1),
              )
            : 999.0;

        final parts = w.fullName
            .trim()
            .split(RegExp(r'\s+'))
            .where((p) => p.isNotEmpty)
            .toList();
        final init = parts.isEmpty
            ? 'W'
            : (parts.length >= 2
                ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
                : parts[0]
                    .substring(0, parts[0].length >= 2 ? 2 : 1)
                    .toUpperCase());

        return MapWorkerModel(
          id: w.uid,
          name: w.fullName,
          initial: init,
          profession: w.primaryCategoryId.isNotEmpty
              ? w.primaryCategoryId
              : 'Worker',
          distanceKm: km,
          rating: w.rating,
          reviewsCount: w.jobsCompleted,
          pricePerVisit: w.visitFee.toInt(),
          hasCnicVerified: w.badges?['cnicVerified'] == true || w.isVerified,
          isOnline: w.isAvailable,
          relativeX: 0.5,
          relativeY: 0.5,
          lat: hasCoords ? wLat : null,
          lng: hasCoords ? wLng : null,
          photoUrl: w.photoUrl,
          categoryKeywords: [
            w.primaryCategoryId,
            ...w.categoryIds,
            ...w.skills,
          ],
        );
      }).toList()
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

      state = state.copyWith(allWorkers: mapped, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setCategoryFilter(String? category) {
    final clean = category?.trim();
    state = state.copyWith(
      categoryFilter: clean,
      clearCategoryFilter: clean == null || clean.isEmpty,
    );
  }

  Future<void> refresh() async {
    final live = await useLiveGps();
    if (live == null) {
      await _loadNearbyWorkers(state.center, '');
    }
  }

  void selectFilter(int index) {
    state = state.copyWith(selectedFilterIndex: index);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void selectWorker(String? workerId) {
    state = state.copyWith(selectedWorkerId: workerId);
  }
}

final mapSearchProvider =
    NotifierProvider.autoDispose<MapSearchNotifier, MapSearchState>(
  MapSearchNotifier.new,
);
