import 'package:flutter/material.dart';
import 'package:sahulatgher/theme/app_color.dart';

class RoleModel {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  
  const RoleModel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });
}

const List<RoleModel> roleItems = [
  RoleModel(
    title: 'Client',
    subtitle: 'Find trusted professionals for your home needs.',
    icon: Icons.person_outline,
    iconColor: AppColors.green,
    iconBackground: AppColors.greenLight,
  ),
  RoleModel(
    title: 'Worker',
    subtitle: 'Find jobs and earn money with your skills.',
    icon: Icons.work_outline,
    iconColor: AppColors.orange,
    iconBackground: AppColors.orangeLight,
  ),
  RoleModel(
    title: 'Business',
    subtitle: 'Hire staff for your company or business.',
    icon: Icons.apartment,
    iconColor: AppColors.navy,
    iconBackground: Color(0xFFEEF1F5),
  ),
];
