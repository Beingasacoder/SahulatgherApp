import 'package:flutter/material.dart';

class BusinessInvoice {
  final String number;
  final String title;
  final String? urduTitle;
  final String amount;
  final String status;
  final String? urduStatus;

  const BusinessInvoice({
    required this.number,
    required this.title,
    this.urduTitle,
    required this.amount,
    required this.status,
    this.urduStatus,
  });
}

class BusinessAlert {
  final String title;
  final String description;
  final String time;
  final String? urduTitle;
  final String? urduDescription;
  final String? urduTime;
  final IconData icon;
  final Color color;

  const BusinessAlert({
    required this.title,
    required this.description,
    required this.time,
    this.urduTitle,
    this.urduDescription,
    this.urduTime,
    required this.icon,
    required this.color,
  });
}

class BusinessAccountData {
  static const invoices = [
    BusinessInvoice(
      number: 'INV-098',
      title: 'Plumbing Materials',
      urduTitle: 'پلمبنگ سامان',
      amount: 'Rs 15,000',
      status: 'Overdue',
      urduStatus: 'میعاد ختم',
    ),
    BusinessInvoice(
      number: 'INV-095',
      title: 'Electrical Service',
      urduTitle: 'الیکٹریکل سروس',
      amount: 'Rs 27,500',
      status: 'Pending',
      urduStatus: 'زیر التواء',
    ),
    BusinessInvoice(
      number: 'INV-092',
      title: 'Slab Construction',
      urduTitle: 'لینٹر کی تعمیر',
      amount: 'Rs 85,000',
      status: 'Paid',
      urduStatus: 'ادا شدہ',
    ),
    BusinessInvoice(
      number: 'INV-089',
      title: 'Wall Plastering',
      urduTitle: 'دیوار کا پلستر',
      amount: 'Rs 57,500',
      status: 'Paid',
      urduStatus: 'ادا شدہ',
    ),
  ];

  static const todayAlerts = [
    BusinessAlert(
      title: 'New Application Received',
      urduTitle: 'نئی درخواست موصول ہوئی',
      description: 'Sajid Khan applied for the Mason post.',
      urduDescription: 'ساجد خان نے مستری کے لیے درخواست دی ہے۔',
      time: '10 minutes ago',
      urduTime: '10 منٹ پہلے',
      icon: Icons.person_outline,
      color: Colors.orange,
    ),
    BusinessAlert(
      title: 'Staff Attendance Alert',
      urduTitle: 'اسٹاف حاضری الرٹ',
      description: 'Muhammad Ali has started his duty.',
      urduDescription: 'محمد علی نے اپنی ڈیوٹی شروع کر دی ہے۔',
      time: '1 hour ago',
      urduTime: '1 گھنٹہ پہلے',
      icon: Icons.check,
      color: Color(0xFF168653),
    ),
  ];

  static const weeklyAlerts = [
    BusinessAlert(
      title: 'Contract Renewal',
      urduTitle: 'معاہدے کی تجدید',
      description: 'Kashif Electrician contract expires in 3 days.',
      urduDescription: 'کاشف الیکٹریشن کا معاہدہ 3 دن میں ختم ہو جائے گا۔',
      time: 'Yesterday',
      urduTime: 'کل',
      icon: Icons.warning_amber_rounded,
      color: Colors.orange,
    ),
    BusinessAlert(
      title: 'Invoice Overdue Alert',
      urduTitle: 'انوائس میعاد ختم الرٹ',
      description: 'Payment deadline for INV-098 has passed.',
      urduDescription: 'INV-098 کی ادائیگی کی آخری تاریخ گزر چکی ہے۔',
      time: '2 days ago',
      urduTime: '2 دن پہلے',
      icon: Icons.error_outline,
      color: Colors.red,
    ),
  ];

  static const previousAlerts = [
    BusinessAlert(
      title: 'Sajid Mahmood Hired',
      urduTitle: 'ساجد محمود بھرتی ہو گیا',
      description: 'Your new staff member has been added.',
      urduDescription: 'آپ کا نیا عملہ شامل ہو گیا ہے۔',
      time: '5 days ago',
      urduTime: '5 دن پہلے',
      icon: Icons.check,
      color: Color(0xFF168653),
    ),
  ];
}