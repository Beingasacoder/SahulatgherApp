import 'package:flutter/material.dart';
import 'package:sahulatgher/theme/app_color.dart';

class WorkerCertificateModel {
  final String title;
  final String? urduTitle;
  final String subtitle;
  final String? urduSubtitle;
  final IconData icon;
  final Color iconColor;
  final bool isVerified;
  final String? filePath;

  const WorkerCertificateModel({
    required this.title,
    this.urduTitle,
    required this.subtitle,
    this.urduSubtitle,
    required this.icon,
    required this.iconColor,
    this.isVerified = false,
    this.filePath,
  });

  bool get canUpload => true;

  String localizedTitle(bool isUrdu) =>
      isUrdu && urduTitle != null ? urduTitle! : title;

  String localizedSubtitle(bool isUrdu) =>
      isUrdu && urduSubtitle != null ? urduSubtitle! : subtitle;

  WorkerCertificateModel copyWith({
    String? title,
    String? urduTitle,
    String? subtitle,
    String? urduSubtitle,
    IconData? icon,
    Color? iconColor,
    bool? isVerified,
    String? filePath,
  }) {
    return WorkerCertificateModel(
      title: title ?? this.title,
      urduTitle: urduTitle ?? this.urduTitle,
      subtitle: subtitle ?? this.subtitle,
      urduSubtitle: urduSubtitle ?? this.urduSubtitle,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      isVerified: isVerified ?? this.isVerified,
      filePath: filePath ?? this.filePath,
    );
  }
}

const List<WorkerCertificateModel> workerCertificates = [
  WorkerCertificateModel(
    title: 'Electrician License',
    urduTitle: 'الیکٹریشن کا لائسنس',
    subtitle: 'Verified',
    urduSubtitle: 'تصدیق شدہ',
    icon: Icons.article_outlined,
    iconColor: AppColors.green,
    isVerified: true,
  ),
  WorkerCertificateModel(
    title: 'Experience Letter',
    urduTitle: 'تجربے کا لیٹر',
    subtitle: 'No file selected',
    urduSubtitle: 'کوئی فائل منتخب نہیں',
    icon: Icons.description_outlined,
    iconColor: AppColors.navy,
  ),
  WorkerCertificateModel(
    title: 'Training Certificate',
    urduTitle: 'تربیتی سرٹیفکیٹ',
    subtitle: 'No file selected',
    urduSubtitle: 'کوئی فائل منتخب نہیں',
    icon: Icons.workspace_premium_outlined,
    iconColor: AppColors.navy,
  ),
];
