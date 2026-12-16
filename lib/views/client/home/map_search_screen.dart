import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/models/map_search/map_worker_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/viewmodels/map_search/map_search_provider.dart';
import 'package:sahulatgher/views/widgets/map_search/map_widgets.dart';

class MapSearchScreen extends ConsumerStatefulWidget {
  final String? category;

  const MapSearchScreen({super.key, this.category});

  @override
  ConsumerState<MapSearchScreen> createState() => _MapSearchScreenState();
}

class _MapSearchScreenState extends ConsumerState<MapSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(mapSearchProvider.notifier).setCategoryFilter(widget.category);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onBookWorker(MapWorkerModel worker) {
    final strings = ref.read(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final model = ElectricianModel(
      workerId: worker.id.length > 5 ? worker.id : null,
      name: worker.name,
      initial: worker.initial,
      rating: worker.rating.toStringAsFixed(1),
      jobs: '${worker.reviewsCount}',
      distance: worker.distanceKm.toStringAsFixed(1),
      price: '${worker.pricePerVisit}',
      status: worker.isOnline ? 'Available now' : 'Available tomorrow',
      category: worker.localizedProfession(isUrdu),
      photoUrl: worker.photoUrl,
      cnicVerified: worker.hasCnicVerified,
      policeVerified: worker.hasCnicVerified,
    );

    Navigator.of(context, rootNavigator: true).pushNamed(
      AppRoutes.clientWorkerDetail,
      arguments: model,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mapSearchProvider);
    final notifier = ref.read(mapSearchProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final workers = state.filteredWorkers;

    ref.listen<LatLng>(
      mapSearchProvider.select((s) => s.center),
      (prev, next) {
        if (prev != next) {
          try {
            _mapController.move(next, 14.0);
          } catch (_) {}
        }
      },
    );

    final filterTabs = [
      strings.nearbyFilter,
      strings.availableFilter,
      strings.rating4Plus,
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: AppColors.splashBackground,
          elevation: 0,
          foregroundColor: Colors.white,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: Text(
            strings.mapSearchTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.more_horiz, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: Column(
              children: [
                // 1. Top Section: Interactive Map + Floating Search & Filters
                Expanded(
                  flex: 5,
                  child: Stack(
                    children: [
                      // Real Interactive OpenStreetMap View
                      Positioned.fill(
                        child: Stack(
                          children: [
                            FlutterMap(
                              mapController: _mapController,
                              options: MapOptions(
                                initialCenter: state.center,
                                initialZoom: 13.5,
                              ),
                              children: [
                                TileLayer(
                                  urlTemplate:
                                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName:
                                      'com.example.sahulatgher',
                                ),
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: state.center,
                                      width: 44,
                                      height: 44,
                                      child: Tooltip(
                                        message: isUrdu
                                            ? 'آپ کی لوکیشن'
                                            : 'Your Location',
                                        child: const Icon(
                                          Icons.my_location,
                                          color: AppColors.orange,
                                          size: 30,
                                        ),
                                      ),
                                    ),
                                    for (int i = 0; i < workers.length; i++)
                                      Marker(
                                        point: (workers[i].lat != null &&
                                                workers[i].lng != null)
                                            ? LatLng(
                                                workers[i].lat!,
                                                workers[i].lng!,
                                              )
                                            : LatLng(
                                                state.center.latitude +
                                                    ((i % 3) - 1) * 0.008,
                                                state.center.longitude +
                                                    ((i ~/ 3) - 1) * 0.008,
                                              ),
                                        width: 84,
                                        height: 60,
                                        child: GestureDetector(
                                          onTap: () {
                                            if (state.selectedWorkerId ==
                                                workers[i].id) {
                                              _onBookWorker(workers[i]);
                                            } else {
                                              notifier
                                                  .selectWorker(workers[i].id);
                                              if (workers[i].lat != null &&
                                                  workers[i].lng != null) {
                                                try {
                                                  _mapController.move(
                                                    LatLng(
                                                      workers[i].lat!,
                                                      workers[i].lng!,
                                                    ),
                                                    15.0,
                                                  );
                                                } catch (_) {}
                                              }
                                            }
                                          },
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: state.selectedWorkerId ==
                                                          workers[i].id
                                                      ? AppColors.green
                                                      : AppColors.navy,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  workers[i].name.split(' ').first,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Icon(
                                                Icons.location_pin,
                                                size: state.selectedWorkerId ==
                                                        workers[i].id
                                                    ? 36
                                                    : 30,
                                                color: state.selectedWorkerId ==
                                                        workers[i].id
                                                    ? AppColors.green
                                                    : AppColors.navy,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            Positioned(
                              right: 12,
                              bottom: 16,
                              child: FloatingActionButton.small(
                                heroTag: 'recenter_map_btn',
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.navy,
                                onPressed: () async {
                                  final live = await notifier.useLiveGps();
                                  final target = live ?? state.center;
                                  _mapController.move(target, 14.0);
                                },
                                child: const Icon(Icons.my_location, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Floating Search Bar & Filter Chips at Top of Map (Responsive)
                      Positioned(
                        top: 12,
                        left: 0,
                        right: 0,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: Responsive.contentMaxWidth(context),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Clean Search Container
                                  Container(
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                        width: 1.0,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.08),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        const SizedBox(width: 12),
                                        const Icon(
                                          Icons.search,
                                          color: Color(0xFF64748B),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: TextField(
                                            controller: _searchController,
                                            onChanged: notifier.setSearchQuery,
                                            textAlignVertical:
                                                TextAlignVertical.center,
                                            textDirection: isUrdu
                                                ? TextDirection.rtl
                                                : TextDirection.ltr,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: Color(0xFF1E293B),
                                              fontWeight: FontWeight.w500,
                                            ),
                                            decoration: InputDecoration(
                                              hintText:
                                                  strings.searchWorkerNearbyHint,
                                              hintStyle: const TextStyle(
                                                color: Color(0xFF64748B),
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.normal,
                                              ),
                                              border: InputBorder.none,
                                              isDense: true,
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 12,
                                                horizontal: 4,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (_searchController.text.isNotEmpty)
                                          IconButton(
                                            icon: const Icon(
                                              Icons.close,
                                              size: 18,
                                              color: Color(0xFF64748B),
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(
                                              minWidth: 32,
                                              minHeight: 32,
                                            ),
                                            onPressed: () {
                                              _searchController.clear();
                                              notifier.setSearchQuery('');
                                            },
                                          ),
                                        const SizedBox(width: 8),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  // Filter Pills Row (Nearby, Available, Rating 4+)
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    physics: const BouncingScrollPhysics(),
                                    child: Row(
                                      children: [
                                        for (int index = 0;
                                            index < filterTabs.length;
                                            index++) ...[
                                          InkWell(
                                            onTap: () =>
                                                notifier.selectFilter(index),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 7.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: state.selectedFilterIndex ==
                                                        index
                                                    ? AppColors.green
                                                    : Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color:
                                                      state.selectedFilterIndex ==
                                                              index
                                                          ? AppColors.green
                                                          : const Color(0xFFE2E8F0),
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withValues(
                                                        alpha: 0.05),
                                                    blurRadius: 4,
                                                    offset: const Offset(0, 1),
                                                  ),
                                                ],
                                              ),
                                              child: Text(
                                                filterTabs[index],
                                                style: TextStyle(
                                                  color:
                                                      state.selectedFilterIndex ==
                                                              index
                                                          ? Colors.white
                                                          : const Color(0xFF334155),
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Bottom Section: Nearby Workers List Panel
                Expanded(
                  flex: 5,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag Grabber Bar
                        Center(
                          child: Container(
                            width: 38,
                            height: 4,
                            margin: const EdgeInsets.only(top: 10, bottom: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFCBD5E1),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),

                        // Header: "Paas ke Workers" & "3 Workers Online"
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                strings.nearbyWorkers,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                strings.workersOnlineText(workers.length),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.green,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 4),

                        // Workers List
                        Expanded(
                          child: state.isLoading && workers.isEmpty
                              ? const Center(child: CircularProgressIndicator())
                              : workers.isEmpty
                                  ? Center(
                                      child: Text(
                                        isUrdu
                                            ? 'کوئی ورکر نہیں ملا'
                                            : 'No workers found nearby',
                                        style: const TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 14,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      controller: _scrollController,
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        6,
                                        16,
                                        16,
                                      ),
                                      itemCount: workers.length,
                                      itemBuilder: (context, index) {
                                        final worker = workers[index];
                                        final isSelected =
                                            state.selectedWorkerId == worker.id;

                                        return NearbyWorkerCard(
                                          worker: worker,
                                          isSelected: isSelected,
                                          onTap: () {
                                            notifier.selectWorker(worker.id);
                                            final target = (worker.lat != null &&
                                                    worker.lng != null)
                                                ? LatLng(
                                                    worker.lat!,
                                                    worker.lng!,
                                                  )
                                                : LatLng(
                                                    state.center.latitude +
                                                        ((index % 3) - 1) *
                                                            0.008,
                                                    state.center.longitude +
                                                        ((index ~/ 3) - 1) *
                                                            0.008,
                                                  );
                                            try {
                                              _mapController.move(target, 15.0);
                                            } catch (_) {}
                                          },
                                          onBook: () => _onBookWorker(worker),
                                        );
                                      },
                                    ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
