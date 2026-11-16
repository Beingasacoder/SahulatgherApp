import 'package:flutter/material.dart';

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