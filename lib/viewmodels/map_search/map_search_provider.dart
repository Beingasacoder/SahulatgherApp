import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/models/map_search/map_worker_model.dart';

const List<MapWorkerModel> kDefaultMapWorkers = [
  MapWorkerModel(
    id: '1',
    name: 'Ahmed Khan',
    initial: 'AK',
    profession: 'Electrician',
    urduProfession: 'الیکٹریشن',
    distanceKm: 1.2,
    rating: 4.8,
    reviewsCount: 216,
    pricePerVisit: 600,
    hasCnicVerified: true,
    isOnline: true,
    relativeX: 0.22,
    relativeY: 0.32,
  ),
  MapWorkerModel(
    id: '2',
    name: 'Rashid Ali',
    initial: 'RA',
    profession: 'Plumber',
    urduProfession: 'پلمبر',
    distanceKm: 2.1,
    rating: 4.5,
    reviewsCount: 98,
    pricePerVisit: 400,
    hasCnicVerified: false,
    isOnline: true,
    relativeX: 0.68,
    relativeY: 0.45,
  ),
  MapWorkerModel(
    id: '3',
    name: 'Fatima Bibi',
    initial: 'FB',
    profession: 'Maid',
    urduProfession: 'ماسی / صفائی',
    distanceKm: 0.8,
    rating: 4.9,
    reviewsCount: 340,
    pricePerVisit: 500,
    hasCnicVerified: false,
    isOnline: true,
    relativeX: 0.28,
    relativeY: 0.58,
  ),
  MapWorkerModel(
    id: '4',
    name: 'Tariq Mehmood',
    initial: 'TM',
    profession: 'Carpenter',
    urduProfession: 'کارپینٹر',
    distanceKm: 1.6,
    rating: 4.7,
    reviewsCount: 142,
    pricePerVisit: 700,
    hasCnicVerified: true,
    isOnline: true,
    relativeX: 0.58,
    relativeY: 0.28,
  ),
  MapWorkerModel(
    id: '5',
    name: 'Zubair Painter',
    initial: 'ZP',
    profession: 'Painter',
    urduProfession: 'پینٹر',
    distanceKm: 1.9,
    rating: 4.8,
    reviewsCount: 175,
    pricePerVisit: 650,
    hasCnicVerified: true,
    isOnline: true,
    relativeX: 0.42,
    relativeY: 0.22,
  ),
];

class MapSearchState {
  final int selectedFilterIndex; // 0: Nearby, 1: Available, 2: Rating 4+
  final String searchQuery;
  final String? selectedWorkerId;
  final String? categoryFilter;
  final List<MapWorkerModel> allWorkers;

  const MapSearchState({
    this.selectedFilterIndex = 0,
    this.searchQuery = '',
    this.selectedWorkerId,
    this.categoryFilter,
    this.allWorkers = kDefaultMapWorkers,
  });

  MapSearchState copyWith({
    int? selectedFilterIndex,
    String? searchQuery,
    String? selectedWorkerId,
    String? categoryFilter,
    List<MapWorkerModel>? allWorkers,
  }) {
    return MapSearchState(
      selectedFilterIndex: selectedFilterIndex ?? this.selectedFilterIndex,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedWorkerId: selectedWorkerId ?? this.selectedWorkerId,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      allWorkers: allWorkers ?? this.allWorkers,
    );
  }

  List<MapWorkerModel> get filteredWorkers {
    var list = List<MapWorkerModel>.from(allWorkers);

    // Apply search query first (if user types in search bar)
    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      list = list.where((w) {
        return w.name.toLowerCase().contains(q) ||
            w.profession.toLowerCase().contains(q) ||
            (w.urduProfession != null && w.urduProfession!.contains(q));
      }).toList();
    }

    // Apply Filter Tab:
    // 0: Nearby (All sorted by distance)
    // 1: Available (Only isOnline)
    // 2: Rating 4+ (rating >= 4.5)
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

class MapSearchNotifier extends Notifier<MapSearchState> {
  @override
  MapSearchState build() {
    return const MapSearchState();
  }

  void setCategoryFilter(String? category) {
    state = state.copyWith(categoryFilter: category);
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
    NotifierProvider<MapSearchNotifier, MapSearchState>(MapSearchNotifier.new);
