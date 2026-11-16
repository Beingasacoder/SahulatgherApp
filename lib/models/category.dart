import 'package:flutter/material.dart';

const bool kTintCategoryIcons = false;

class ServiceCategory {
  final String name;
  final String urdu;
  final String iconPath; // SVG asset path

  final Color fg;

  const ServiceCategory(this.name, this.urdu, this.iconPath, this.fg);

  ColorFilter? get tint =>
      kTintCategoryIcons ? ColorFilter.mode(fg, BlendMode.srcIn) : null;
}

const List<ServiceCategory> kCategories = [
  ServiceCategory(
    'Electrician',
    'الیکٹریشن',
    'assets/icons/category/IconBg1.svg',
    Color(0xFFD99A00),
  ),
  ServiceCategory(
    'Plumber',
    'پلمبر',
    'assets/icons/category/IconBg2.svg',
    Color(0xFFD6E8FA),
  ),
  ServiceCategory(
    'Maid',
    'ماسی',
    'assets/icons/category/Iconbg3.svg',
    Color(0xFFF8DADF),
  ),
  ServiceCategory(
    'Driver',
    'ڈرائیور',
    'assets/icons/category/IconBg4.svg',
    Color(0xFFDCDDEE),
  ),
  ServiceCategory(
    'AC Repair',
    'اے سی ریپئر',
    'assets/icons/category/IconBg5.svg',
    Color(0xFFD3F0F5),
  ),
  ServiceCategory(
    'Carpenter',
    'کارپینٹر',
    'assets/icons/category/IconBg8.svg',
    Color(0xFFEFE2CF),
  ),
  ServiceCategory(
    'Cook',
    'باورچی',
    'assets/icons/category/IconBg6.svg',
    Color(0xFFFDD9C8),
  ),
  ServiceCategory(
    'Tent',
    'ٹینٹ',
    'assets/icons/category/IconBg7.svg',
    Color(0xFFE6D9F2),
  ),
];

const String kAllCities = 'Sab Shehar';
const List<String> kCities = [
  kAllCities,
  'Islamabad',
  'Lahore',
  'Karachi',
  'Bahawalpur',
];
