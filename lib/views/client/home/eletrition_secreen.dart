import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:sahulatgher/core/localization/app_strings.dart';
import 'package:sahulatgher/core/routes/app_routes.dart';
import 'package:sahulatgher/core/services/address_service.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/core/services/location_native_service.dart';
import 'package:sahulatgher/core/utils/household_category_helper.dart';
import 'package:sahulatgher/core/utils/resonsive/utils.dart';
import 'package:sahulatgher/models/eletrition.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/theme/app_color.dart';
import 'package:sahulatgher/views/widgets/electrition_card.dart';
import 'package:sahulatgher/views/widgets/electrition_filter.dart';

final _clientLiveLatLngProvider = FutureProvider.autoDispose<LatLng?>((ref) async {
  final defaultAddr = ref.watch(defaultAddressProvider);
  if (defaultAddr != null && defaultAddr.lat != 0 && defaultAddr.lng != 0) {
    return LatLng(defaultAddr.lat, defaultAddr.lng);
  }
  final gps = await LocationNativeService.requestLocation();
  if (gps.granted && gps.latitude != null && gps.longitude != null) {
    return LatLng(gps.latitude!, gps.longitude!);
  }
  return null;
});

final _categoryWorkersProvider = StreamProvider.autoDispose
    .family<List<ElectricianModel>, ({String? category, bool isUnskilled})>(
        (ref, arg) {
  final category = arg.category;
  final isUnskilled = arg.isUnskilled;
  final defaultAddr = ref.watch(defaultAddressProvider);
  final liveGps = ref.watch(_clientLiveLatLngProvider).value;
  final userLatLng = (defaultAddr != null &&
          defaultAddr.lat != 0 &&
          defaultAddr.lng != 0)
      ? LatLng(defaultAddr.lat, defaultAddr.lng)
      : liveGps;
  final userCity = (defaultAddr?.city ?? '').trim().toLowerCase();

  bool matchesCategory(WorkerModel w, String? rawCategory) {
    if (rawCategory == null || rawCategory.trim().isEmpty) return true;
    final query = rawCategory.toLowerCase().trim();
    final haystack = <String>[
      w.primaryCategoryId.toLowerCase(),
      ...w.categoryIds.map((e) => e.toLowerCase()),
      ...w.skills.map((e) => e.toLowerCase()),
      w.city.toLowerCase(),
    ].join(' ');

    if (haystack.contains(query)) return true;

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
      final queryInGroup = group.any((k) => query.contains(k));
      if (queryInGroup && group.any((k) => haystack.contains(k))) {
        return true;
      }
    }
    return false;
  }

  Query<Map<String, dynamic>> query =
      FirebaseFirestore.instance.collection('workers');
  if (isUnskilled) {
    query = query.where('employedBy', isNull: true);
  }

  return query.limit(50).snapshots().map((snap) {
    const dist = Distance();
    final matched = snap.docs
        .map(WorkerModel.fromFirestore)
        .where((w) {
          if (w.fullName.trim().isEmpty) return false;
          if (isUnskilled) {
            if (w.employedBy != null && w.employedBy!.isNotEmpty) return false;
            if (userCity.isNotEmpty &&
                w.city.trim().isNotEmpty &&
                w.city.trim().toLowerCase() != userCity) {
              return false;
            }
          }
          return matchesCategory(w, category);
        })
        .toList();

    matched.sort((a, b) {
      final aVerified = a.isVerified || a.verificationStatus == 'approved';
      final bVerified = b.isVerified || b.verificationStatus == 'approved';
      if (aVerified != bVerified) return bVerified ? 1 : -1;
      return b.rating.compareTo(a.rating);
    });

    return matched.map((w) {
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

      String distanceStr = '';
      if (userLatLng != null &&
          w.lat != null &&
          w.lng != null &&
          w.lat != 0 &&
          w.lng != 0) {
        distanceStr = dist
            .as(LengthUnit.Kilometer, userLatLng, LatLng(w.lat!, w.lng!))
            .toStringAsFixed(1);
      }

      return ElectricianModel(
        workerId: w.uid,
        name: w.fullName,
        initial: init,
        rating: w.rating > 0 ? w.rating.toStringAsFixed(1) : '0.0',
        jobs: '${w.jobsCompleted}',
        distance: distanceStr,
        price: '${w.visitFee > 0 ? w.visitFee.toInt() : 500}',
        status: w.isAvailable ? 'Available now' : 'Offline',
        category: w.primaryCategoryId.isNotEmpty
            ? w.primaryCategoryId
            : (category ?? 'Worker'),
        photoUrl: w.photoUrl,
        cnicVerified: w.badges?['cnicVerified'] == true || w.isVerified,
        policeVerified: w.badges?['policeVerified'] == true,
      );
    }).toList();
  });
});

class _ElectricianFilterUiState {
  final bool nearMe;
  final bool rating4Plus;
  final bool availableToday;

  const _ElectricianFilterUiState({
    this.nearMe = false,
    this.rating4Plus = false,
    this.availableToday = false,
  });

  _ElectricianFilterUiState copyWith({
    bool? nearMe,
    bool? rating4Plus,
    bool? availableToday,
  }) {
    return _ElectricianFilterUiState(
      nearMe: nearMe ?? this.nearMe,
      rating4Plus: rating4Plus ?? this.rating4Plus,
      availableToday: availableToday ?? this.availableToday,
    );
  }
}

class _ElectricianFilterNotifier
    extends AutoDisposeNotifier<_ElectricianFilterUiState> {
  @override
  _ElectricianFilterUiState build() => const _ElectricianFilterUiState();

  void setNearMe(bool value) => state = state.copyWith(nearMe: value);
  void toggleRating4Plus() =>
      state = state.copyWith(rating4Plus: !state.rating4Plus);
  void toggleAvailableToday() =>
      state = state.copyWith(availableToday: !state.availableToday);
}

final _electricianFilterProvider = NotifierProvider.autoDispose<
    _ElectricianFilterNotifier, _ElectricianFilterUiState>(
  _ElectricianFilterNotifier.new,
);

class ElectricianScreen extends ConsumerWidget {
  final String? category;

  const ElectricianScreen({super.key, this.category});

  String _resolveCategoryTitle(String? category, AppStrings strings) {
    if (category == null || category.trim().isEmpty) {
      return strings.electricians;
    }
    final lower = category.toLowerCase().trim();
    final isUrdu = strings.isUrdu;

    if (lower.contains('electric') || lower.contains('bijli')) {
      return isUrdu ? 'الیکٹریشنز' : 'Electricians';
    }
    if (lower.contains('plumb')) {
      return isUrdu ? 'پلمبرز' : 'Plumbers';
    }
    if (lower.contains('carpent') || lower.contains('barhai')) {
      return isUrdu ? 'کارپینٹرز' : 'Carpenters';
    }
    if (lower.contains('paint') || lower.contains('rang')) {
      return isUrdu ? 'پینٹرز' : 'Painters';
    }
    if (lower.contains('maid') ||
        lower.contains('kaam wali') ||
        lower.contains('clean')) {
      return isUrdu ? 'ماسی / ملازمین' : 'Maids & Cleaners';
    }
    if (lower.contains('ac') || lower.contains('refriger')) {
      return isUrdu ? 'اے سی ٹیکنیشنز' : 'AC Technicians';
    }
    if (lower.contains('driver')) {
      return isUrdu ? 'ڈرائیورز' : 'Drivers';
    }
    if (lower.contains('cook') ||
        lower.contains('bawarchi') ||
        lower.contains('chef')) {
      return isUrdu ? 'ماہر باورچی' : 'Professional Cooks';
    }
    return category;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final filterState = ref.watch(_electricianFilterProvider);
    final hPad = Responsive.horizontalPadding(context);

    // Read category from widget or route arguments
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    String? effectiveCategory = category;
    if (effectiveCategory == null || effectiveCategory.trim().isEmpty) {
      if (routeArgs is String) {
        effectiveCategory = routeArgs;
      } else if (routeArgs != null) {
        try {
          effectiveCategory = (routeArgs as dynamic).name ??
              (routeArgs as dynamic)['title'] ??
              (routeArgs as dynamic)['subtitle'] ??
              routeArgs.toString();
        } catch (_) {
          effectiveCategory = routeArgs.toString();
        }
      }
    }

    final title = _resolveCategoryTitle(effectiveCategory, strings);
    final liveCats = ref.watch(mainCategoriesProvider).value ?? const [];
    final matchedCat = liveCats.where((c) =>
        effectiveCategory != null &&
        (c.nameEn.toLowerCase() == effectiveCategory.toLowerCase() ||
            c.id == effectiveCategory));
    final isUnskilled = matchedCat.isNotEmpty
        ? matchedCat.first.type == 'unskilled'
        : isHouseholdCategory(effectiveCategory ?? '');
    final matchedCategoryId =
        matchedCat.isNotEmpty ? matchedCat.first.id : (effectiveCategory ?? '');

    final workersAsync = ref.watch(_categoryWorkersProvider(
        (category: effectiveCategory, isUnskilled: isUnskilled)));
    var workers = workersAsync.value ?? const <ElectricianModel>[];

    if (filterState.rating4Plus) {
      workers = workers.where((w) {
        final r = double.tryParse(w.rating) ?? 0.0;
        return r >= 4.7;
      }).toList();
    }

    if (filterState.availableToday) {
      workers = workers.where((w) {
        return w.status.toLowerCase().contains('now') ||
            w.status.toLowerCase().contains('today');
      }).toList();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_horiz, color: Colors.white),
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
              const SizedBox(height: 16),

              // Filter Chips Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  children: [
                    // Near Me -> Unselected by default, opens Map Search Screen when clicked
                    ElectricianFilterChip(
                      title: strings.nearMe,
                      icon: Icons.location_on_outlined,
                      isSelected: filterState.nearMe,
                      onTap: () {
                        ref
                            .read(_electricianFilterProvider.notifier)
                            .setNearMe(true);
                        Navigator.of(context)
                            .pushNamed(
                          AppRoutes.clientMapSearch,
                          arguments: effectiveCategory ?? 'Electrician',
                        )
                            .then((_) {
                          if (context.mounted) {
                            ref
                                .read(_electricianFilterProvider.notifier)
                                .setNearMe(false);
                          }
                        });
                      },
                    ),
                    const SizedBox(width: 8),

                    // Rating 4+
                    ElectricianFilterChip(
                      title: strings.rating4Plus,
                      icon: Icons.star_outline,
                      isSelected: filterState.rating4Plus,
                      onTap: () {
                        ref
                            .read(_electricianFilterProvider.notifier)
                            .toggleRating4Plus();
                      },
                    ),
                    const SizedBox(width: 8),

                    // Available Today
                    ElectricianFilterChip(
                      title: strings.availableToday,
                      icon: Icons.access_time,
                      isSelected: filterState.availableToday,
                      onTap: () {
                        ref
                            .read(_electricianFilterProvider.notifier)
                            .toggleAvailableToday();
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Subheading
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  children: [
                    Text(
                      strings.availableProfessionals,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${workers.length} ${strings.found}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Workers List
              Expanded(
                child: workersAsync.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : workers.isEmpty
                    ? Center(
                        child: Text(
                          strings.isUrdu
                              ? 'کوئی کاریگر دستیاب نہیں ہے'
                              : 'No professionals available',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textGrey,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 20),
                        itemCount: workers.length,
                        itemBuilder: (context, index) {
                          return ElectricianCard(
                            person: workers[index],
                            onTap: () {
                              if (isUnskilled) {
                                Navigator.of(
                                  context,
                                  rootNavigator: true,
                                ).pushNamed(
                                  AppRoutes.clientHousehold,
                                  arguments: {
                                    'category': effectiveCategory ?? 'Household',
                                    'categoryId': matchedCategoryId,
                                  },
                                );
                                return;
                              }
                              Navigator.of(
                                context,
                                rootNavigator: true,
                              ).pushNamed(
                                AppRoutes.clientWorkerDetail,
                                arguments: workers[index],
                              );
                            },
                          );
                        },
                      ),
              ),
              if (isUnskilled)
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.buttonHeight(context),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pushNamed(
                          AppRoutes.clientHousehold,
                          arguments: {
                            'category': effectiveCategory ?? 'Household',
                            'categoryId': matchedCategoryId,
                          },
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        strings.isUrdu
                            ? 'اسٹاف کی درخواست دیں'
                            : 'Request ${effectiveCategory ?? 'Staff'}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
