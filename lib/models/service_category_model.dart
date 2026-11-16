import 'package:flutter/material.dart';

class ServiceCategoryItem {
  final String id;
  final String englishName;
  final String urduName;
  final int workerCount;
  final int? startingPrice;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;

  const ServiceCategoryItem({
    required this.id,
    required this.englishName,
    required this.urduName,
    required this.workerCount,
    this.startingPrice,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
  });
}

class ServiceCategorySection {
  final String title;
  final String? subtitleBanner;
  final List<ServiceCategoryItem> items;

  const ServiceCategorySection({
    required this.title,
    this.subtitleBanner,
    required this.items,
  });
}

