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

  ServiceCategoryItem copyWith({
    String? id,
    String? englishName,
    String? urduName,
    int? workerCount,
    int? startingPrice,
    IconData? icon,
    Color? iconBgColor,
    Color? iconColor,
  }) {
    return ServiceCategoryItem(
      id: id ?? this.id,
      englishName: englishName ?? this.englishName,
      urduName: urduName ?? this.urduName,
      workerCount: workerCount ?? this.workerCount,
      startingPrice: startingPrice ?? this.startingPrice,
      icon: icon ?? this.icon,
      iconBgColor: iconBgColor ?? this.iconBgColor,
      iconColor: iconColor ?? this.iconColor,
    );
  }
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

