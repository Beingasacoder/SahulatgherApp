import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkerCategoryModel {
  final String label;
  final IconData icon;
  final bool isSkilled;

  const WorkerCategoryModel({
    required this.label,
    required this.icon,
    required this.isSkilled,
  });
}

List<WorkerCategoryModel>? _cachedWorkerCategories;

final workerCategoriesListProvider =
    FutureProvider<List<WorkerCategoryModel>>((ref) async {
  if (_cachedWorkerCategories != null && _cachedWorkerCategories!.isNotEmpty) {
    return _cachedWorkerCategories!;
  }
  try {
    final snap = await FirebaseFirestore.instance
        .collection('categories')
        .where('active', isEqualTo: true)
        .get();

    if (snap.docs.isNotEmpty) {
      final list = snap.docs.map((doc) {
        final data = doc.data();
        final name = (data['name'] as String?) ??
            (data['englishName'] as String?) ??
            doc.id;
        final isSkilled = data['isSkilled'] == true;
        return WorkerCategoryModel(
          label: name,
          icon: _mapCategoryIcon(name),
          isSkilled: isSkilled,
        );
      }).toList();
      _cachedWorkerCategories = list;
      return list;
    }
  } catch (e) {
    debugPrint('Error loading categories from Firestore: $e');
  }

  _cachedWorkerCategories = workerCategories;
  return workerCategories;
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
    label: 'Electrician',
    icon: Icons.bolt_rounded,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    label: 'Plumber',
    icon: Icons.water_drop_outlined,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    label: 'AC Tech',
    icon: Icons.air_rounded,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    label: 'Painter',
    icon: Icons.format_paint_outlined,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    label: 'Carpenter',
    icon: Icons.hardware_rounded,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    label: 'Welder',
    icon: Icons.shield_outlined,
    isSkilled: true,
  ),
  WorkerCategoryModel(
    label: 'Maid',
    icon: Icons.auto_awesome_rounded,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    label: 'Cook',
    icon: Icons.soup_kitchen_outlined,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    label: 'Driver',
    icon: Icons.directions_car_outlined,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    label: 'Guard',
    icon: Icons.security_rounded,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    label: 'Gardener',
    icon: Icons.yard_outlined,
    isSkilled: false,
  ),
  WorkerCategoryModel(
    label: 'Helper',
    icon: Icons.groups_outlined,
    isSkilled: false,
  ),
];