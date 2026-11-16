import 'package:flutter/material.dart';
import 'package:sahulatgher/theme/app_color.dart';

enum AppLanguage { urdu, english }

class LanguageModel {
  final AppLanguage language;
  final String title;
  final String description;
  final Color iconColor;
  final IconData icon;

  const LanguageModel({
    required this.language,
    required this.title,
    required this.description,
    required this.iconColor,
    required this.icon,
  });
}

const List<LanguageModel> languageItems = [
  LanguageModel(
    language: AppLanguage.urdu,
    title: 'اردو',
    description: 'آسان بکنگ، تصدیق شدہ پیشہ ور افراد، اور محفوظ ادائیگیاں.',
    iconColor: AppColors.green,
    icon: Icons.language,
  ),
  LanguageModel(
    language: AppLanguage.english,
    title: 'English',
    description: 'Easy booking, verified professionals, and secure payments.',

    iconColor: AppColors.navy,
    icon: Icons.language,
  ),
];
