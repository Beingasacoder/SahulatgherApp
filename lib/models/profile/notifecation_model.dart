import 'package:flutter/material.dart';

class NotificationModel {
  final String? id;
  final String? type;
  final String? refId;
  final String title;
  final String message;
  final String time;
  final String? urduTitle;
  final String? urduMessage;
  final String? urduTime;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final bool isUnread;

  const NotificationModel({
    this.id,
    this.type,
    this.refId,
    required this.title,
    required this.message,
    required this.time,
    this.urduTitle,
    this.urduMessage,
    this.urduTime,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    this.isUnread = false,
  });

  NotificationModel copyWith({
    String? id,
    String? type,
    String? refId,
    String? title,
    String? message,
    String? time,
    String? urduTitle,
    String? urduMessage,
    String? urduTime,
    IconData? icon,
    Color? iconColor,
    Color? iconBg,
    bool? isUnread,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      refId: refId ?? this.refId,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      urduTitle: urduTitle ?? this.urduTitle,
      urduMessage: urduMessage ?? this.urduMessage,
      urduTime: urduTime ?? this.urduTime,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      iconBg: iconBg ?? this.iconBg,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}

const demoNotifications = [
  NotificationModel(
    title: 'Work Started!',
    urduTitle: 'کام شروع ہو گیا!',
    message:
        'Sajid (Electrician) has arrived at your home and started the work.',
    urduMessage:
        'ساجد (الیکٹریشن) آپ کے گھر پہنچ گیا ہے اور کام شروع کر دیا ہے۔',
    time: 'Just now',
    urduTime: 'ابھی ابھی',
    icon: Icons.bolt,
    iconColor: Color(0xFFE8803A),
    iconBg: Color(0xFFFFF0C9),
    isUnread: true,
  ),
  NotificationModel(
    title: 'New Bid Received!',
    urduTitle: 'نئی بولی موصول ہوئی!',
    message:
        'Kamran Khan (Plumber) has submitted a bid of Rs. 1,800 for your plumbing work.',
    urduMessage:
        'کامران خان (پلمبر) نے آپ کے پلمبنگ کے کام کے لیے 1,800 روپے کی بولی جمع کروائی ہے۔',
    time: '1 hour ago',
    urduTime: '1 گھنٹہ پہلے',
    icon: Icons.handyman,
    iconColor: Color(0xFF23834E),
    iconBg: Color(0xFFE6F3EB),
    isUnread: true,
  ),
  NotificationModel(
    title: 'Booking Confirmed',
    urduTitle: 'بکنگ کی تصدیق ہو گئی',
    message: 'Your maid service has been confirmed for tomorrow at 9:00 AM.',
    urduMessage: 'آپ کی ملازمہ سروس کل صبح 9:00 بجے کے لیے کنفرم ہو گئی ہے۔',
    time: '2 hours ago',
    urduTime: '2 گھنٹے پہلے',
    icon: Icons.check_circle_outline,
    iconColor: Color(0xFF3B6FD4),
    iconBg: Color(0xFFE3ECFB),
  ),
  NotificationModel(
    title: 'Payment Pending',
    urduTitle: 'ادائیگی زیر التواء ہے',
    message: 'Payment of Rs. 3,500 for Zahid Ahmed (AC Repair) is pending.',
    urduMessage: 'زاہد احمد (اے سی مرمت) کی 3,500 روپے کی ادائیگی باقی ہے۔',
    time: '1 day ago',
    urduTime: '1 دن پہلے',
    icon: Icons.attach_money,
    iconColor: Color(0xFFE53935),
    iconBg: Color(0xFFFDE3E3),
  ),
  NotificationModel(
    title: 'Share Your Review',
    urduTitle: 'اپنی رائے شیئر کریں',
    message: 'How was your experience with Asif Ali? Share your feedback.',
    urduMessage: 'آصف علی کے ساتھ آپ کا تجربہ کیسا رہا؟ اپنی رائے دیں۔',
    time: '2 days ago',
    urduTime: '2 دن پہلے',
    icon: Icons.star_outline,
    iconColor: Color(0xFFFF9800),
    iconBg: Color(0xFFFFF0C9),
  ),
];
