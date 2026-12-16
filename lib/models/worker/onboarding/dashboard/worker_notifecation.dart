import 'package:flutter/material.dart';

class WorkerNotificationModel {
  final String id;
  final String? type;
  final String? refId;
  final String title;
  final String? urduTitle;
  final String message;
  final String? urduMessage;
  final String time;
  final String? urduTime;
  final bool isUnread;
  final IconData icon;
  final Color iconColor;

  const WorkerNotificationModel({
    required this.id,
    this.type,
    this.refId,
    required this.title,
    this.urduTitle,
    required this.message,
    this.urduMessage,
    required this.time,
    this.urduTime,
    required this.isUnread,
    required this.icon,
    required this.iconColor,
  });

  WorkerNotificationModel copyWith({
    bool? isUnread,
  }) {
    return WorkerNotificationModel(
      id: id,
      type: type,
      refId: refId,
      title: title,
      urduTitle: urduTitle,
      message: message,
      urduMessage: urduMessage,
      time: time,
      urduTime: urduTime,
      isUnread: isUnread ?? this.isUnread,
      icon: icon,
      iconColor: iconColor,
    );
  }
}
