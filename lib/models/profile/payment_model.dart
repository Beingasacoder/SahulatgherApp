import 'package:flutter/material.dart';
import 'package:sahulatgher/theme/app_color.dart';

class PaymentMethodModel {
  final String title;
  final String? badge;
  final Color badgeColor;
  final IconData? icon;

  const PaymentMethodModel({
    required this.title,
    this.badge,
    this.badgeColor = AppColors.green,
    this.icon,
  });
}

class PaymentModel {
  final int serviceFee;
  final int platformCharges;

  const PaymentModel({required this.serviceFee, required this.platformCharges});

  int get total => serviceFee + platformCharges;
}

const paymentMethods = [
  PaymentMethodModel(
    title: 'Cash after Work (COD)',
    icon: Icons.payments_outlined,
  ),
  PaymentMethodModel(
    title: 'JazzCash Mobile Wallet',
    badge: 'JAZZ',
    badgeColor: Color(0xFFE31E24),
  ),
  PaymentMethodModel(
    title: 'Easypaisa Wallet',
    badge: 'EP',
    badgeColor: Color(0xFF2E9E4F),
  ),
];

const paymentDetails = PaymentModel(serviceFee: 3000, platformCharges: 500);
