import 'package:flutter/material.dart';

class WorkerOnboardingReviewModel {
  final String name;
  final String category;
  final String experience;
  final String workArea;
  final String about;
  final List<WorkerReviewPhoto> photos;

  const WorkerOnboardingReviewModel({
    required this.name,
    required this.category,
    required this.experience,
    required this.workArea,
    required this.about,
    required this.photos,
  });
}

class WorkerReviewPhoto {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const WorkerReviewPhoto({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });
}
