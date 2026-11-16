import 'package:flutter/material.dart';

class WorkerCertificateModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isVerified;
  final bool canUpload;

  const WorkerCertificateModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    this.isVerified = false,
    this.canUpload = false,
  });
}