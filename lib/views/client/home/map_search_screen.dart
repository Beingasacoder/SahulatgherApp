import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/confim_booking.dart';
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

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onBookWorker(MapWorkerModel worker) {
    final strings = ref.read(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final confirmData = ConfirmBookingModel(
      workerName: worker.name,
      workerInitials: worker.initial,
      service: worker.localizedProfession(isUrdu),
      dateTime: isUrdu ? 'آج · 15 منٹ میں' : 'Today · In 15 mins',
      address: isUrdu ? 'موجودہ پتہ (قریب ترین مستری)' : 'Current Location (Nearby)',
      paymentMethod: isUrdu ? 'کام مکمل ہونے پر نقد (Cash)' : 'Cash on completion',
      serviceCharge: worker.pricePerVisit,
      platformFee: 50,
    );

    Navigator.of(context, rootNavigator: true).pushNamed(
      AppRoutes.clientConfirmBooking,
      arguments: confirmData,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mapSearchProvider);
    final notifier = ref.read(mapSearchProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final isUrdu = strings.isUrdu;
    final workers = state.filteredWorkers;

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
                      // Google Maps Vector Canvas Background
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final mapWidth = constraints.maxWidth;
                            final mapHeight = constraints.maxHeight;

                            return Stack(
                              children: [
                                CustomPaint(
                                  size: Size(mapWidth, mapHeight),
                                  painter: GoogleMapsPainter(),
                                ),

                                // Center User Location Pin (Orange)
                                Positioned(
                                  left: mapWidth * 0.48 - 19,
                                  top: mapHeight * 0.48 - 25,
                                  child: const CenterLocationPin(),
                                ),

                                // Floating Worker Pins on Map
                                ...workers.map((worker) {
                                  final posX = (worker.relativeX * mapWidth)
                                      .clamp(10.0, mapWidth - 145.0);
                                  final posY = (worker.relativeY * mapHeight)
                                      .clamp(110.0, mapHeight - 65.0);
                                  final isSelected =
                                      state.selectedWorkerId == worker.id;

                                  return Positioned(
                                    left: posX,
                                    top: posY,
                                    child: MapWorkerMarker(
                                      worker: worker,
                                      isSelected: isSelected,
                                      onTap: () {
                                        notifier.selectWorker(worker.id);
                                      },
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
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
                          child: workers.isEmpty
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
