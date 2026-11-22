import 'package:flutter/material.dart';

class WorkerWorkSampleModel {
  final String id;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final String? imagePath;
  final String? imageUrl;
  final String? publicId;

  const WorkerWorkSampleModel({
    required this.id,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.imagePath,
    this.imageUrl,
    this.publicId,
  });
}

final List<WorkerWorkSampleModel> initialWorkSamples = [
  const WorkerWorkSampleModel(
    id: '1',
    icon: Icons.electric_bolt_rounded,
    backgroundColor: Color(0xFF334155),
    iconColor: Colors.amber,
  ),
  const WorkerWorkSampleModel(
    id: '2',
    icon: Icons.handyman_rounded,
    backgroundColor: Color(0xFF1E3A56),
    iconColor: Colors.lightBlueAccent,
  ),
  const WorkerWorkSampleModel(
    id: '3',
    icon: Icons.plumbing_rounded,
    backgroundColor: Color(0xFF475569),
    iconColor: Colors.white,
  ),
  const WorkerWorkSampleModel(
    id: '4',
    icon: Icons.electrical_services_rounded,
    backgroundColor: Color(0xFF374151),
    iconColor: Colors.orangeAccent,
  ),
];