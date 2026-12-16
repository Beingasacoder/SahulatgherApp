import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sahulatgher/core/services/category_cache_service.dart';

class WorkerCategoryModel {
  final String? id;
  final String label;
  final String? urduLabel;
  final IconData icon;
  final String iconString;
  final bool isSkilled;

  const WorkerCategoryModel({
    this.id,
    required this.label,
    this.urduLabel,
    required this.icon,
    this.iconString = '',
    required this.isSkilled,
  });
}

/// Live list of active Admin categories from Firestore (`mainCategoriesProvider`).
final workerCategoriesListProvider =
    Provider<AsyncValue<List<WorkerCategoryModel>>>((ref) {
  final catsAsync = ref.watch(mainCategoriesProvider);
  return catsAsync.whenData((cats) {
    final sorted = [...cats]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return sorted.map((c) {
      final nameEn = c.nameEn.trim().isNotEmpty ? c.nameEn.trim() : c.id;
      final nameUr = c.nameLocal.trim().isNotEmpty ? c.nameLocal.trim() : null;
      final isSkilled = c.type.toLowerCase() != 'unskilled';
      return WorkerCategoryModel(
        id: c.id,
        label: nameEn,
        urduLabel: nameUr,
        icon: _mapCategoryIcon(nameEn),
        iconString: c.icon,
        isSkilled: isSkilled,
      );
    }).toList();
  });
});

IconData _mapCategoryIcon(String name) {
  final l = name.toLowerCase();
  if (l.contains('electr')) return Icons.bolt_rounded;
  if (l.contains('plumb')) return Icons.water_drop_outlined;
  if (l.contains('ac') || l.contains('air')) return Icons.air_rounded;
  if (l.contains('paint')) return Icons.format_paint_outlined;
  if (l.contains('carpent')) return Icons.hardware_rounded;
  if (l.contains('weld')) return Icons.shield_outlined;
  if (l.contains('maid') || l.contains('clean')) return Icons.auto_awesome_rounded;
  if (l.contains('cook')) return Icons.soup_kitchen_outlined;
  if (l.contains('driv')) return Icons.directions_car_outlined;
  if (l.contains('guard') || l.contains('secur')) return Icons.security_rounded;
  if (l.contains('garden')) return Icons.yard_outlined;
  return Icons.handyman_outlined;
}

const List<WorkerCategoryModel> workerCategories = [
  WorkerCategoryModel(
    id: 'electrician',
    label: 'Electrician',
    icon: Icons.bolt_rounded,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    id: 'plumber',
    label: 'Plumber',
    icon: Icons.water_drop_outlined,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    id: 'ac_technician',
    label: 'AC Tech',
    icon: Icons.air_rounded,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    id: 'painter',
    label: 'Painter',
    icon: Icons.format_paint_outlined,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    id: 'carpenter',
    label: 'Carpenter',
    icon: Icons.hardware_rounded,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    id: 'welder',
    label: 'Welder',
    icon: Icons.shield_outlined,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    id: 'maid',
    label: 'Maid',
    icon: Icons.auto_awesome_rounded,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    id: 'cook',
    label: 'Cook',
    icon: Icons.soup_kitchen_outlined,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    id: 'driver',
    label: 'Driver',
    icon: Icons.directions_car_outlined,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    id: 'guard',
    label: 'Guard',
    icon: Icons.security_rounded,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    id: 'gardener',
    label: 'Gardener',
    icon: Icons.yard_outlined,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    id: 'helper',
    label: 'Helper',
    icon: Icons.groups_outlined,
    isSkilled: false,
  ),
];
