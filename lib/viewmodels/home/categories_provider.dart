import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';
import 'package:sahulatgher/models/firebase/category_firebase_model.dart';
import 'package:sahulatgher/models/firebase/worker_model.dart';
import 'package:sahulatgher/models/service_category_model.dart';

const List<ServiceCategorySection> kDefaultCategorySections = [
  // Section 1: Home Services (converted from Roman Urdu "Ghar ke Kaam")
  ServiceCategorySection(
    title: 'Home Services',
    items: [
      ServiceCategoryItem(
        id: 'maid',
        englishName: 'Maid',
        urduName: 'کام والی',
        workerCount: 0,
        icon: Icons.person_outline,
        iconBgColor: Color(0xFFFDE8EE),
        iconColor: Color(0xFFE11D48),
      ),
      ServiceCategoryItem(
        id: 'cook',
        englishName: 'Cook',
        urduName: 'باورچی',
        workerCount: 0,
        icon: Icons.soup_kitchen_outlined,
        iconBgColor: Color(0xFFFDE8EE),
        iconColor: Color(0xFFE11D48),
      ),
      ServiceCategoryItem(
        id: 'driver',
        englishName: 'Driver',
        urduName: 'ڈرائیور',
        workerCount: 0,
        icon: Icons.directions_car_outlined,
        iconBgColor: Color(0xFFFDE8EE),
        iconColor: Color(0xFFE11D48),
      ),
      ServiceCategoryItem(
        id: 'guard',
        englishName: 'Guard',
        urduName: 'چوکیدار',
        workerCount: 0,
        icon: Icons.shield_outlined,
        iconBgColor: Color(0xFFFDE8EE),
        iconColor: Color(0xFFE11D48),
      ),
      ServiceCategoryItem(
        id: 'gardener',
        englishName: 'Gardener',
        urduName: 'مالی',
        workerCount: 0,
        icon: Icons.local_florist_outlined,
        iconBgColor: Color(0xFFFDE8EE),
        iconColor: Color(0xFFE11D48),
      ),
      ServiceCategoryItem(
        id: 'helper',
        englishName: 'Helper',
        urduName: 'مزدور',
        workerCount: 0,
        icon: Icons.groups_outlined,
        iconBgColor: Color(0xFFFDE8EE),
        iconColor: Color(0xFFE11D48),
      ),
    ],
  ),

  // Section 2: Skilled Trades
  ServiceCategorySection(
    title: 'Skilled Trades',
    subtitleBanner: 'Lowest rates & best verified workers',
    items: [
      ServiceCategoryItem(
        id: 'electrician',
        englishName: 'Electrician',
        urduName: 'بجلی والا',
        workerCount: 0,
        startingPrice: 500,
        icon: Icons.bolt_rounded,
        iconBgColor: Color(0xFFFEE2E2),
        iconColor: Color(0xFFEF4444),
      ),
      ServiceCategoryItem(
        id: 'plumber',
        englishName: 'Plumber',
        urduName: 'نل والا',
        workerCount: 0,
        startingPrice: 400,
        icon: Icons.water_drop_outlined,
        iconBgColor: Color(0xFFE0F2FE),
        iconColor: Color(0xFF0284C7),
      ),
      ServiceCategoryItem(
        id: 'carpenter',
        englishName: 'Carpenter',
        urduName: 'مستری',
        workerCount: 0,
        startingPrice: 600,
        icon: Icons.hardware_outlined,
        iconBgColor: Color(0xFFFEF3C7),
        iconColor: Color(0xFFD97706),
      ),
      ServiceCategoryItem(
        id: 'painter',
        englishName: 'Painter',
        urduName: 'رنگ والا',
        workerCount: 0,
        startingPrice: 450,
        icon: Icons.format_paint_outlined,
        iconBgColor: Color(0xFFCFFAFE),
        iconColor: Color(0xFF0891B2),
      ),
      ServiceCategoryItem(
        id: 'ac_technician',
        englishName: 'AC Technician',
        urduName: 'اے سی والا',
        workerCount: 0,
        startingPrice: 800,
        icon: Icons.ac_unit_rounded,
        iconBgColor: Color(0xFFF1F5F9),
        iconColor: Color(0xFF475569),
      ),
      ServiceCategoryItem(
        id: 'welder',
        englishName: 'Welder',
        urduName: 'ویلڈر',
        workerCount: 0,
        startingPrice: 700,
        icon: Icons.local_fire_department_outlined,
        iconBgColor: Color(0xFFFFEDD5),
        iconColor: Color(0xFFEA580C),
      ),
      ServiceCategoryItem(
        id: 'grill_builder',
        englishName: 'Grill Builder',
        urduName: 'گرل والا',
        workerCount: 0,
        startingPrice: 750,
        icon: Icons.grid_view_rounded,
        iconBgColor: Color(0xFFDCFCE7),
        iconColor: Color(0xFF16A34A),
      ),
    ],
  ),
];

/// Live stream calculating actual registered worker counts per category from Firestore
final categoryWorkerCountMapProvider =
    StreamProvider<Map<String, int>>((ref) {
  final liveCats = ref.watch(mainCategoriesProvider).value ??
      const <CategoryFirebaseModel>[];

  return FirebaseFirestore.instance
      .collection('workers')
      .snapshots()
      .map((snap) {
    final workers = snap.docs
        .map(WorkerModel.fromFirestore)
        .where((w) => w.fullName.trim().isNotEmpty)
        .toList();

    bool matches(WorkerModel w, String rawCategory) {
      final query = rawCategory.toLowerCase().trim();
      if (query.isEmpty) return false;
      final haystack = <String>[
        w.primaryCategoryId.toLowerCase(),
        ...w.categoryIds.map((e) => e.toLowerCase()),
        ...w.skills.map((e) => e.toLowerCase()),
        w.profession.toLowerCase(),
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
        ['guard', 'chowkidar', 'security'],
        ['garden', 'mali', 'plant'],
        ['help', 'mazdoor', 'labor'],
        ['weld', 'loha', 'iron'],
        ['grill', 'gate', 'fabricat'],
      ];
      for (final group in groups) {
        final queryInGroup = group.any((k) => query.contains(k));
        if (queryInGroup && group.any((k) => haystack.contains(k))) {
          return true;
        }
      }
      return false;
    }

    int countFor({required String id, required String name}) {
      final idLower = id.toLowerCase().trim();
      final nameLower = name.toLowerCase().trim();
      return workers.where((w) {
        return matches(w, name) ||
            matches(w, id) ||
            (idLower.isNotEmpty &&
                (w.primaryCategoryId.toLowerCase() == idLower ||
                    w.categoryIds.any((cid) => cid.toLowerCase() == idLower))) ||
            (nameLower.isNotEmpty &&
                (w.primaryCategoryId.toLowerCase() == nameLower ||
                    w.categoryIds.any((cid) => cid.toLowerCase() == nameLower)));
      }).length;
    }

    final counts = <String, int>{};
    for (final cat in liveCats) {
      final count = countFor(id: cat.id, name: cat.nameEn);
      counts[cat.id.toLowerCase()] = count;
      if (cat.nameEn.trim().isNotEmpty) {
        counts[cat.nameEn.trim().toLowerCase()] = count;
      }
    }
    return counts;
  });
});

IconData _iconForCategory(String name, String iconHint, bool isUnskilled) {
  final l = '$name $iconHint'.toLowerCase();
  if (l.contains('electr')) return Icons.bolt_rounded;
  if (l.contains('plumb') || l.contains('water')) {
    return Icons.water_drop_outlined;
  }
  if (l.contains('carpent') || l.contains('wood')) return Icons.hardware_outlined;
  if (l.contains('paint')) return Icons.format_paint_outlined;
  if (l.contains('ac') || l.contains('cool')) return Icons.ac_unit_rounded;
  if (l.contains('weld')) return Icons.local_fire_department_outlined;
  if (l.contains('grill')) return Icons.grid_view_rounded;
  if (l.contains('maid') || l.contains('clean')) return Icons.person_outline;
  if (l.contains('cook') || l.contains('chef')) {
    return Icons.soup_kitchen_outlined;
  }
  if (l.contains('driv')) return Icons.directions_car_outlined;
  if (l.contains('guard') || l.contains('secur')) return Icons.shield_outlined;
  if (l.contains('garden') || l.contains('plant')) {
    return Icons.local_florist_outlined;
  }
  if (l.contains('help') || l.contains('labor')) return Icons.groups_outlined;
  return isUnskilled ? Icons.home_repair_service_outlined : Icons.handyman_outlined;
}

class ClientCategoriesNotifier
    extends Notifier<List<ServiceCategorySection>> {
  @override
  List<ServiceCategorySection> build() {
    final liveCounts =
        ref.watch(categoryWorkerCountMapProvider).value ?? const {};
    final activeCats =
        ref.watch(mainCategoriesProvider).value ??
            const <CategoryFirebaseModel>[];

    final sorted = [...activeCats]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    ServiceCategoryItem toItem(CategoryFirebaseModel c, bool isHomeServices) {
      final eng = c.nameEn.trim().isNotEmpty ? c.nameEn.trim() : c.id;
      final urd = c.nameLocal.trim().isNotEmpty ? c.nameLocal.trim() : eng;
      final count = liveCounts[c.id.toLowerCase()] ??
          liveCounts[eng.toLowerCase()] ??
          c.workerCount ??
          0;
      return ServiceCategoryItem(
        id: c.id,
        englishName: eng,
        urduName: urd,
        workerCount: count,
        startingPrice: c.minRate,
        icon: _iconForCategory(eng, c.icon, isHomeServices),
        iconBgColor: isHomeServices
            ? const Color(0xFFFDE8EE)
            : const Color(0xFFE0F2FE),
        iconColor: isHomeServices
            ? const Color(0xFFE11D48)
            : const Color(0xFF0284C7),
      );
    }

    final homeItems = sorted
        .where((c) => c.type.toLowerCase() == 'unskilled')
        .map((c) => toItem(c, true))
        .toList();
    final skilledItems = sorted
        .where((c) => c.type.toLowerCase() != 'unskilled')
        .map((c) => toItem(c, false))
        .toList();

    return [
      if (homeItems.isNotEmpty)
        ServiceCategorySection(
          title: 'Home Services',
          subtitleBanner: 'Lowest daily / monthly rates guaranteed',
          items: homeItems,
        ),
      if (skilledItems.isNotEmpty)
        ServiceCategorySection(
          title: 'Skilled Trades',
          items: skilledItems,
        ),
    ];
  }
}

final clientCategoriesProvider =
    NotifierProvider<ClientCategoriesNotifier, List<ServiceCategorySection>>(
  ClientCategoriesNotifier.new,
);
